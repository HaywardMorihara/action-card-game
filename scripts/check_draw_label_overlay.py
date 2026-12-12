#!/usr/bin/env python3
"""Verify the optional 16px overlay matches every supplied draw glyph."""
from pathlib import Path
from PIL import Image
ROOT=Path(__file__).resolve().parents[1]
PACK=ROOT/'assets/art/asset_packs/rpg_asset_pack_v2.0'
source=Image.open(PACK/'pickups/draw_pickup.png').convert('RGBA')
overlay=Image.open(PACK/'expansion/pickup_feedback/draw_label_dark.png').convert('RGBA')
assert source.size==(48,16) and overlay.size==(16,16)
assert {color for _,color in overlay.getcolors(256)} <= {(0,0,0,0),(116,63,57,255)}
for frame in range(3):
 for y in range(16):
  for x in range(16):
   base=source.getpixel((frame*16+x,y))
   cover=overlay.getpixel((x,y))
   if y<4:
    assert (cover[3]==255) == (base==(255,231,98,255)), (frame,x,y)
   else:
    assert cover[3]==0, (frame,x,y)
print('PASS: dark glyph covers exactly the original lettering in all three frames; body, shadow and alpha remain unchanged')
world=ROOT/'world/pickups/draw_pickup.png'
if world.is_file():
 assert Image.open(world).convert('RGBA').tobytes()==source.tobytes()
 print('PASS: supplied sheet matches current game pickup pixels')
else:
 print('SKIP: current game pickup comparison; standalone pack has no world asset')
