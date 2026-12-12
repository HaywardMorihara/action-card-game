#!/usr/bin/env python3
"""Check source derivation, particle cells and optional game-pixel parity."""
from pathlib import Path
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]
PACK=ROOT/'assets/art/asset_packs/rpg_asset_pack_v2.0'
src=Image.open(PACK/'decoratives/autumn/leaves.png').convert('RGBA')
out=Image.open(PACK/'game_layouts/autumn_leaves_particle.png').convert('RGBA')
assert src.size==(8,4) and out.size==(8,8)
for y in range(8):
    for x in range(8):
        original=src.getpixel((x,y)) if y<4 else (0,0,0,0)
        expected=original if original[3]==255 else (0,0,0,0)
        assert out.getpixel((x,y))==expected,(x,y)
for index in range(4):
    frame=out.crop((2*index,0,2*index+2,8))
    assert frame.getbbox() is not None, index
    assert frame.crop((0,4,2,8)).getbbox() is None, index
print('PASS: exact opaque-source derivation, transparent padding and four 2x8 particle frames')
world=ROOT/'world'
game=world/'decoratives/autumn/leaves.png'
if not world.exists():
    print('SKIP: game parity (world directory absent)')
elif not game.is_file():
    raise FileNotFoundError(f'Game world exists but {game} is missing')
else:
    existing=Image.open(game).convert('RGBA')
    assert existing.size==out.size and existing.tobytes()==out.tobytes(), 'Game leaf texture differs'
    print('PASS: exact decoded RGBA parity with current game texture')
