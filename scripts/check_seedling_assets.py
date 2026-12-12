#!/usr/bin/env python3
"""Check seedling asset dimensions, palette, frame contact, and original pose."""
from pathlib import Path
from PIL import Image
ROOT=Path(__file__).resolve().parents[1]
BASE=ROOT/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion'
OUT=BASE/'seedling'
colors=['63c64d','327345','193d3f','743f39','b86f50','ffe762','fb922b','e53b44','ffffff']
allowed={tuple(bytes.fromhex(x))+(255,) for x in colors}|{(0,0,0,0)}
for action,count in [('idle',4),('move',4),('attack',5),('hit',3),('death',5)]:
 im=Image.open(OUT/f'seedling_{action}.png').convert('RGBA')
 assert im.size==(16*count,64) and {color for _,color in im.getcolors(256)}<=allowed, action
 for row in range(4):
  frames=[im.crop((16*i,16*row,16*(i+1),16*(row+1))) for i in range(count)]
  for i,f in enumerate(frames):
   if action=='death' and i==4: assert f.getbbox() is None; continue
   assert f.getbbox(),(action,row,i)
   if action=='move' and i in (1,3): assert f.getbbox()[3]==14,(action,row,i)
   else: assert f.getbbox()[3]==15,(action,row,i)
  assert len({f.tobytes() for f in frames})>= (3 if action=='idle' else count-1),(action,row)
 print('PASS:',action,'size, palette, alpha and frame contact')
# The amber option must preserve every silhouette and all non-crown pixels;
# its contrasting red hit flash and release flecks are intentional.
for action,count in [('idle',4),('move',4),('attack',5),('hit',3),('death',5)]:
 green=Image.open(OUT/f'seedling_{action}.png').convert('RGBA')
 amber=Image.open(OUT/'amber'/f'seedling_{action}.png').convert('RGBA')
 assert amber.size==green.size and {color for _,color in amber.getcolors(256)}<=allowed, action
 assert amber.getchannel('A').tobytes()==green.getchannel('A').tobytes(), action
 for y in range(64):
  for x in range(16*count):
   before=green.getpixel((x,y));after=amber.getpixel((x,y))
   if before==(99,198,77,255): expected=(251,146,43,255)
   elif ((action=='hit' and x//16==1) or (action=='attack' and x//16 in (2,3))) and before==(255,231,98,255): expected=(229,59,68,255)
   else: expected=before
   assert after==expected,(action,x,y,before,after)
 print('PASS: amber',action,'silhouette, palette, cues and source correspondence')
original=Image.open(BASE/'enemy_seedling.png').convert('RGBA').crop((0,0,16,16))
neutral=Image.open(OUT/'seedling_idle.png').convert('RGBA').crop((0,0,16,16))
assert original.tobytes()==neutral.tobytes()
mask=Image.open(OUT/'seedling_shadow.png').convert('RGBA')
assert mask.size==(16,16) and {color for _,color in mask.getcolors(256)}<={(0,0,0,0),(255,255,255,255)} and mask.getbbox()
print('PASS: original neutral pose preserved, binary-alpha shadow mask')
