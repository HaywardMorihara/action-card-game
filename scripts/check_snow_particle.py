#!/usr/bin/env python3
"""Check the independent particle texture and optional game-size comparison."""
from pathlib import Path
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]
PARTICLE=ROOT/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/ambient/snow_particle_16.png'
GAME=ROOT/'world/decoratives/christmas/snowflake.png'
palette={tuple(bytes.fromhex(c))+(255,) for c in 'e4a672 b86f50 743f39 3f2832 9e2835 e53b44 fb922b ffe762 63c64d 327345 193d3f 4f6781 afbfd2 ffffff 2ce8f4 0484d1'.split()}|{(0,0,0,0)}
im=Image.open(PARTICLE).convert('RGBA')
assert im.size==(16,16)
pixels=im.get_flattened_data() if hasattr(im,'get_flattened_data') else im.getdata()
assert set(pixels)<=palette
alpha=im.getchannel('A')
values=alpha.get_flattened_data() if hasattr(alpha,'get_flattened_data') else alpha.getdata()
assert alpha.getbbox()==(7,7,9,9) and sum(v==255 for v in values)==4
print('PASS: 16x16 binary-alpha, Endesga-16 particle with centered 2x2 footprint')
if not (ROOT/'world').exists():
    print('SKIP: game texture comparison (world directory absent)')
elif not GAME.is_file():
    raise FileNotFoundError(f'Game world exists but {GAME} is missing')
else:
    original=Image.open(GAME).convert('RGBA')
    assert original.size==im.size, 'Game texture dimensions changed'
    assert original.tobytes()!=im.tobytes(), 'Alternative unexpectedly identical to game-only source'
    print('PASS: current game texture has same dimensions; independent alternative differs')
