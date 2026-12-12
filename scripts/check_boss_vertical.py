#!/usr/bin/env python3
"""Check authored vertical boss artwork's facing, cells and color contract."""
from pathlib import Path
from PIL import Image
root=Path(__file__).resolve().parents[1]/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/boss'
allowed={(229,59,68,255),(251,146,43,255),(63,40,50,255),(255,231,98,255),(0,0,0,0)}
eye=(63,40,50,255)
for action,count in [('idle',4),('move',4),('attack',5),('hit',3),('death',5)]:
 im=Image.open(root/f'boss_vertical_{action}.png').convert('RGBA')
 assert im.size==(80*count,160) and {color for _,color in im.getcolors(256)}<=allowed,action
 for row,direction in enumerate(('down','up')):
  for col in range(count):
   f=im.crop((col*80,row*80,(col+1)*80,(row+1)*80)); bbox=f.getbbox()
   if action=='death' and col==4:assert bbox is None;continue
   assert bbox is not None and bbox[0]>=5 and bbox[2]<=75 and bbox[1]>=5 and bbox[3]<=75,(action,direction,col,bbox)
   assert all(len(f.crop((x,y,x+5,y+5)).getcolors(2) or [])==1 for y in range(0,80,5) for x in range(0,80,5)),(action,direction,col)
   colors={color for _,color in f.getcolors(256)}
   if direction=='up':assert eye not in colors,(action,col)
   elif action!='death' or col<3:assert eye in colors,(action,col)
 print('PASS:',action,'vertical facing, cells, 5px grid and binary-alpha palette')
