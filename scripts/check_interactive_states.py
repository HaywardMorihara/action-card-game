#!/usr/bin/env python3
"""Check standalone interactive art sizes, palette and critical frame bounds."""
from pathlib import Path
from PIL import Image
import json
ROOT=Path(__file__).resolve().parents[1]
DIR=ROOT/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/interactive_states'
colors={tuple(bytes.fromhex(x))+(255,) for x in 'e4a672 b86f50 743f39 3f2832 9e2835 e53b44 fb922b ffe762 63c64d 327345 193d3f 4f6781 afbfd2 ffffff 2ce8f4 0484d1'.split()}|{(0,0,0,0)}
manifest=json.loads((DIR/'manifest.json').read_text())
assert {s['name'] for s in manifest['sets']}=={'playmat_focus','playmat_saved','playmat_shuffle','pickup_collect','jack_o_lantern_flicker'}
for s in manifest['sets']:
 w,h=s['size'];im=Image.open(DIR/(s['sheet']+'.png')).convert('RGBA')
 assert im.size==(w*s['frames'],h),s['name']
 assert set(im.get_flattened_data() if hasattr(im,'get_flattened_data') else im.getdata()) <= colors,s['name']
 frames=[im.crop((i*w,0,(i+1)*w,h)) for i in range(s['frames'])]
 assert frames[0].getbbox() and len({f.tobytes() for f in frames})>=2,s['name']
 if s['name'] in ('playmat_saved','pickup_collect'):assert frames[-1].getbbox() is None,s['name']
 if s['name']=='playmat_focus':
  # All focus marks stay in the 4px margin around the original 24x13 frame.
  assert all(f.crop((4,4,28,17)).getbbox() is None for f in frames)
print('PASS: interactive dimensions, palette, transparency, states, clear frames and focus margins')
