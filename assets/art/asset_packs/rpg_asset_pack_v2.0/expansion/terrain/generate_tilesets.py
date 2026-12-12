#!/usr/bin/env python3
"""Generate Godot 4.3 TileSets for the 47-mask terrain atlases.

Source 0 is the transition atlas; source 1 is its surrounding ground strip.
The coordinates come from atlas.json so they stay aligned with TerrainAutotile.
This script uses only the Python standard library and does not regenerate PNGs.
"""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
RES = 'res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain/'
BACKGROUNDS = {
    'grass_earth': 'earth',
    'autumn_earth': 'earth',
    'snow_earth': 'earth',
    'grass_stone': 'stone',
    'cave_stone': 'stone',
    'water_sand': 'sand',
    'water_stone': 'stone',
    'forest_earth': 'earth',
    'marsh_water': 'marshwater',
    'water_grass': 'grass',
    'snow_stone': 'stone',
    'lava_cave': 'cave',
}


def main():
    data = json.loads((HERE / 'atlas.json').read_text(encoding='utf-8'))
    assert data['cell_size'] == [16, 16]
    masks = data['mask_to_atlas']
    assert len(masks) == 47
    coords = {tuple(pos) for pos in masks.values()}
    assert len(coords) == 47
    assert all(0 <= x < 8 and 0 <= y < 6 for x, y in coords)
    assert (7, 5) not in coords
    for name, background in BACKGROUNDS.items():
        lines = [
            '[gd_resource type="TileSet" load_steps=5 format=3]', '',
            f'[ext_resource type="Texture2D" path="{RES}{name}.png" id="1"]',
            f'[ext_resource type="Texture2D" path="{RES}{background}_ground.png" id="2"]', '',
            '[sub_resource type="TileSetAtlasSource" id="Transition"]',
            'texture = ExtResource("1")',
            'texture_region_size = Vector2i(16, 16)',
        ]
        for variant in range(data['variant_count']):
            for x, y in sorted(coords, key=lambda p: (p[1], p[0])):
                lines.append(f'{x}:{y + data["rows_per_variant"] * variant}/0 = 0')
        lines += [
            '', '[sub_resource type="TileSetAtlasSource" id="Ground"]',
            'texture = ExtResource("2")',
            'texture_region_size = Vector2i(16, 16)',
        ]
        lines += [f'{x}:0/0 = 0' for x in range(4)]
        lines += [
            '', '[resource]', 'tile_size = Vector2i(16, 16)',
            'sources/0 = SubResource("Transition")',
            'sources/1 = SubResource("Ground")', '',
        ]
        target = HERE / f'{name}_tileset.tres'
        target.write_text('\n'.join(lines), encoding='utf-8')
        print(target.name)


if __name__ == '__main__':
    main()
