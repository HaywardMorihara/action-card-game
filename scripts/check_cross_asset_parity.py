#!/usr/bin/env python3
"""Check exported terrain seam pixels and original player rest-frame parity.

Requires Pillow; reads the PNGs and atlas metadata without running the builders.
"""
import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
PACK = ROOT / 'assets/art/asset_packs/rpg_asset_pack_v2.0'
TERRAIN = PACK / 'expansion/terrain'


def neighbor_mask(cells, x, y):
    offsets = ((0, -1, 1), (1, -1, 2), (1, 0, 4), (1, 1, 8),
               (0, 1, 16), (-1, 1, 32), (-1, 0, 64), (-1, -1, 128))
    mask = sum(bit for dx, dy, bit in offsets if (x + dx, y + dy) in cells)
    for diagonal, sides in ((2, 5), (8, 20), (32, 80), (128, 65)):
        if mask & sides != sides:
            mask &= ~diagonal
    return mask


def border(image, x, y, side):
    if side == 'left':
        return tuple(image.getpixel((x, y + i)) for i in range(16))
    if side == 'right':
        return tuple(image.getpixel((x + 15, y + i)) for i in range(16))
    if side == 'top':
        return tuple(image.getpixel((x + i, y)) for i in range(16))
    return tuple(image.getpixel((x + i, y + 15)) for i in range(16))


def terrain_seams():
    meta = json.loads((TERRAIN / 'atlas.json').read_text())
    mapping = {int(mask): tuple(pos) for mask, pos in meta['mask_to_atlas'].items()}
    directions = (('horizontal', 4, 3, (1, 1), (2, 1), 'right', 'left'),
                  ('vertical', 3, 4, (1, 1), (1, 2), 'bottom', 'top'))
    for name in meta['pairs']:
        ground_name = 'marshwater' if name == 'marsh_water' else name.split('_', 1)[1]
        with Image.open(TERRAIN / (name + '.png')) as source:
            atlas = source.convert('RGBA')
        with Image.open(TERRAIN / (ground_name + '_ground.png')) as source:
            ground = source.convert('RGBA')
        edges = {}
        for side in ('left', 'right', 'top', 'bottom'):
            edges[None, side] = {border(ground, variant * 16, 0, side) for variant in range(4)}
            for mask, (col, row) in mapping.items():
                edges[mask, side] = {border(atlas, col * 16, (row + 6 * variant) * 16, side)
                                     for variant in range(4)}
        for orientation, width, height, first, second, side_a, side_b in directions:
            positions = [(x, y) for y in range(height) for x in range(width)]
            for bits in range(1 << len(positions)):
                cells = {point for i, point in enumerate(positions) if bits & (1 << i)}
                a = neighbor_mask(cells, *first) if first in cells else None
                b = neighbor_mask(cells, *second) if second in cells else None
                # A singleton union proves every independent variant pair has
                # the same RGBA edge pixels, including the ground variants.
                if len(edges[a, side_a] | edges[b, side_b]) != 1:
                    raise AssertionError(f'{name}: {orientation} seam, occupancy {bits}, masks {a}/{b}')
        print(f'PASS: {name}: 4096 horizontal and vertical arrangements, all variant pairs')


def player_rest_frames():
    with Image.open(PACK / 'player/player-spritesheet.png') as source:
        original = source.convert('RGBA')
    with Image.open(PACK / 'expansion/characters/player_cast.png') as source:
        actions = source.convert('RGBA')
    if original.size != (738, 18) or actions.size != (72, 72):
        raise AssertionError('Unexpected player sheet dimensions')
    for row, (direction, index) in enumerate((('down', 0), ('left', 22), ('right', 26), ('up', 18))):
        for y in range(18):
            for x in range(18):
                old = original.getpixel((index * 18 + x, y))
                # Supplemental poses deliberately omit translucent shadows.
                old = old if old[3] == 255 else (0, 0, 0, 0)
                new = actions.getpixel((x, row * 18 + y))
                if old != new:
                    raise AssertionError(f'Player {direction} rest mismatch at ({x}, {y}): {old} != {new}')
        print(f'PASS: player {direction} action rest matches original opaque idle pixels')


def shadow_and_feet():
    characters = PACK / 'expansion/characters'

    def black_shadow(name):
        with Image.open(characters / name) as source:
            mask = source.convert('RGBA')
        shadow = Image.new('RGBA', mask.size, (0, 0, 0, 0))
        for y in range(mask.height):
            for x in range(mask.width):
                pixel = mask.getpixel((x, y))
                if pixel not in ((0, 0, 0, 0), (255, 255, 255, 255)):
                    raise AssertionError(f'Non-binary shadow mask {name} at ({x}, {y})')
                if pixel[3]:
                    shadow.putpixel((x, y), (0, 0, 0, 128))
        return shadow

    with Image.open(PACK / 'player/player-spritesheet.png') as source:
        original = source.convert('RGBA')
    with Image.open(characters / 'player_cast.png') as source:
        cast = source.convert('RGBA')
    shadow = black_shadow('player_action_shadow.png')
    for row, (direction, index) in enumerate((('down', 0), ('left', 22), ('right', 26), ('up', 18))):
        pose = cast.crop((0, row * 18, 18, (row + 1) * 18))
        old = original.crop((index * 18, 0, (index + 1) * 18, 18))
        if Image.alpha_composite(shadow, pose).tobytes() != old.tobytes():
            raise AssertionError(f'Player {direction} shadow parity mismatch')
    with Image.open(PACK / 'entities/npcs/npc-1.png') as source:
        old_rowan = source.convert('RGBA')
    with Image.open(characters / 'rowan_talk.png') as source:
        rowan = source.convert('RGBA').crop((0, 48, 16, 64))
    if Image.alpha_composite(black_shadow('rowan_shadow.png'), rowan).tobytes() != old_rowan.tobytes():
        raise AssertionError('Rowan up/rest shadow parity mismatch')
    with Image.open(characters / 'player_hit.png') as source:
        hit = source.convert('RGBA')
    for row in range(4):
        feet = hit.crop((0, row * 18 + 14, 18, (row + 1) * 18)).tobytes()
        for col in range(1, 4):
            if hit.crop((col * 18, row * 18 + 14, (col + 1) * 18, (row + 1) * 18)).tobytes() != feet:
                raise AssertionError(f'Player hit foot pixels change in row {row}, frame {col}')
    print('PASS: player/Rowan shadow parity and planted hit feet')


if __name__ == '__main__':
    terrain_seams()
    player_rest_frames()
    shadow_and_feet()
