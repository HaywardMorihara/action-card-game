#!/usr/bin/env python3
"""Hand-authored player and Rowan action sprites. Pillow required."""
from pathlib import Path
from PIL import Image, ImageDraw
OUT=Path(__file__).resolve().parents[1]/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/characters'
OUT.mkdir(parents=True,exist_ok=True)
P={'A':'#743f39','B':'#e4a672','C':'#3f2832','D':'#193d3f','E':'#327345','F':'#b86f50','G':'#fb922b','H':'#ffffff','I':'#4f6781','K':'#afbfd2','L':'#9e2835','M':'#0484d1'}
C={k:tuple(bytes.fromhex(v[1:]))+(255,) for k,v in P.items()}
DIRS=('down','left','right','up')
# Based on the corresponding idle silhouettes in the original player sheet.
# The semi-transparent ground shadow is omitted, leaving shadow rendering to the scene.
BASE={
'down':['..................','.......AAAA.......','......AAAAAA......','.....AAAAAAAA.....','.....ABBBBABA.....','....BABBBBBBAB....','....BBBCBBCBBB....','.....BBCBBCBB.....','.....DBBBBBBD.....','.....CDBBBBDC.....','....CCDCFFCDCC....','....CCDCCHCDCC....','....BFCCHHCCFB....','....BBCCHHCCBB....','......ICIICI......','......IIDDII......','......CC..CC......','..................'],
'left':['..................','.......AAAAA......','......AAAAAAA.....','......BABAAAAA....','......BBBAAAAA....','......BCBBAAAA....','.....BBCBBABAA....','......BBBBBBA.....','......BBBBBA......','.......BBBFEE.....','.......DFDCDE.....','.......CHCCCD.....','......BCHCFBD.....','......BCHCBBD.....','.......CICCI......','........IDII......','.......CCAAA......','..................'],
'right':['..................','......AAAAA.......','.....AAAAAAA......','....AAAAABBB......','....AAAAABBB......','....AAAABBCB......','....AABABBCBB.....','.....ABBBBBB......','......ABBBBB......','.....EEFBBB.......','.....EDCDFD.......','.....DCCCCC.......','.....DBFCHCB......','.....DBBCHCB......','......ICCIC.......','......IIDI........','......AAACC.......','..................'],
'up':['..................','.......AAAA.......','......AAAAAA......','.....AAAAAAAA.....','.....AAAAAAAA.....','....BAAAAAAAAB....','....BAAAAAAAAB....','.....BAAAAAAB.....','.....DEEEEEED.....','.....DEEEEEED.....','....CCEGEEGECC....','....CCDDDDDDCC....','....BFCDDDDCFB....','....BBCDDDDCBB....','......ICCCCI......','......IIDDII......','......CC..CC......','..................']}

def grid(rows):
 assert all(len(r)==len(rows[0]) for r in rows)
 im=Image.new('RGBA',(len(rows[0]),len(rows)))
 for y,row in enumerate(rows):
  for x,key in enumerate(row):
   if key!='.': im.putpixel((x,y),C[key])
 return im

def player_pose(direction,action,phase):
 im=grid(BASE[direction]); d=ImageDraw.Draw(im)
 if action=='cast' and phase in (1,2):
  if direction in ('down','up'):
   # Opposite hands on the two views keep their silhouettes distinct.
   if direction=='down':
    d.rectangle((4,10,5,13),fill=(0,0,0,0))
    if phase==1:
     d.line((5,10,3,8),fill=C['E'],width=2);d.rectangle((2,7,3,8),fill=C['B'])
    else:
     d.line((5,10,2,7),fill=C['E'],width=2);d.rectangle((1,5,3,6),fill=C['B'])
   else:
    d.rectangle((12,10,13,13),fill=(0,0,0,0))
    if phase==1:
     d.line((12,10,14,8),fill=C['E'],width=2);d.rectangle((14,7,15,8),fill=C['B'])
    else:
     d.line((12,10,15,7),fill=C['E'],width=2);d.rectangle((14,5,16,6),fill=C['B'])
  elif direction=='left':
   d.rectangle((6,12,7,13),fill=(0,0,0,0))
   if phase==1:
    d.line((8,11,5,10),fill=C['E'],width=2);d.rectangle((4,9,5,10),fill=C['B'])
   else:
    d.line((8,11,3,10),fill=C['E'],width=2);d.rectangle((1,9,3,10),fill=C['B'])
  else:
   d.rectangle((10,12,11,13),fill=(0,0,0,0))
   if phase==1:
    d.line((9,11,12,10),fill=C['E'],width=2);d.rectangle((12,9,13,10),fill=C['B'])
   else:
    d.line((9,11,14,10),fill=C['E'],width=2);d.rectangle((14,9,16,10),fill=C['B'])
 elif action=='hit' and phase in (1,2):
  # Keep feet planted while the upper body recoils and settles.
  upper=im.crop((0,0,18,14)); lower=im.crop((0,14,18,18))
  if phase==1:
   # A brief warm hair/sleeve flash, using palette colors only.
   px=upper.load()
   for yy in range(14):
    for xx in range(18):
     if px[xx,yy] == C['A']: px[xx,yy]=C['F']
     elif px[xx,yy] == C['D']: px[xx,yy]=C['E']
  im=Image.new('RGBA',(18,18)); im.alpha_composite(lower,(0,14))
  im.alpha_composite(upper,(-1 if phase==1 else 1,1 if phase==1 else 0))
  if phase==1:
   d=ImageDraw.Draw(im)
   if direction!='up':
    if direction=='down': d.point([(6,7),(9,7)],fill=C['F'])
    elif direction=='left': d.point((6,6),fill=C['F'])
    else: d.point((9,6),fill=C['F'])
 return im

def rowan_base(direction):
 im=Image.new('RGBA',(16,16));d=ImageDraw.Draw(im)
 # silhouette derived from the existing Rowan: dark hair, red top, blue trousers.
 if direction=='up':
  rows=['.....CCC........','....CCCCCC......','.....CCCCCC.....','....CCCCCCCC....','....CCCCCCCC....','....CCCCCCCC....','....CCCCCCCC....','.....CCCCCC.....','......BCCB......','......LLLL......','.....LLLLLL.....','.....BLLLLB.....','......MMMM......','......MIIM......','......CCCC......','................']
  return grid(rows)
 if direction=='down':
  d.rectangle((5,2,10,8),fill=C['C']);d.rectangle((4,3,11,7),fill=C['C'])
  d.rectangle((5,4,10,8),fill=C['B']);d.rectangle((4,5,11,7),fill=C['B'])
  d.rectangle((5,2,10,3),fill=C['C']);d.rectangle((5,3,7,4),fill=C['C'])
  d.point([(6,6),(9,6)],fill=C['C'])
 else:
  # Faces left; mirror the completed pose for right.
  d.rectangle((5,2,10,8),fill=C['C']);d.rectangle((4,3,10,7),fill=C['C'])
  d.rectangle((4,4,8,8),fill=C['B']);d.rectangle((3,5,6,6),fill=C['B'])
  d.rectangle((5,2,10,3),fill=C['C']);d.point((5,5),fill=C['C'])
 d.rectangle((6,9,9,9),fill=C['L']);d.rectangle((5,10,10,12),fill=C['L'])
 d.point([(5,11),(10,11)],fill=C['B'])
 d.rectangle((6,13,9,13),fill=C['M']);d.point([(6,14),(9,14)],fill=C['I'])
 d.line((5,15,7,15),fill=C['C']);d.line((8,15,10,15),fill=C['C'])
 if direction=='right': im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
 return im

def rowan_pose(direction,phase):
 im=rowan_base(direction);d=ImageDraw.Draw(im)
 if phase in (1,2):
  # A small conversational hand gesture, not a full locomotion cycle.
  if direction in ('down','up','right'):
   d.point((10,11),fill=C['L']);d.line((10,10,12,8 if phase==2 else 9),fill=C['L'])
   d.point((12,7 if phase==2 else 8),fill=C['B'])
  else:
   d.point((5,11),fill=C['L']);d.line((5,10,3,8 if phase==2 else 9),fill=C['L'])
   d.point((3,7 if phase==2 else 8),fill=C['B'])
 if direction != 'up':
  aligned=Image.new('RGBA',(16,16)); aligned.alpha_composite(im,(0,-1)); im=aligned
 return im

def sheet(name,size,func):
 im=Image.new('RGBA',(size*4,size*4))
 for row,direction in enumerate(DIRS):
  for phase in range(4): im.alpha_composite(func(direction,phase),(size*phase,size*row))
 im.save(OUT/(name+'.png'))
for action in ('cast','hit'):
 sheet('player_'+action,18,lambda d,p:player_pose(d,action,p))
sheet('rowan_talk',16,rowan_pose)
print('Built action sheets in',OUT)

def frames_resource(filename, entries):
 # entries = (sheet name, cell, prefix, durations, fps, loop)
 total=sum(4*len(durations) for _,_,_,durations,_,_ in entries)
 lines=[f'[gd_resource type="SpriteFrames" load_steps={len(entries)+total+1} format=3]','']
 for sheet_name,_,_,_,_,_ in entries:
  lines.append(f'[ext_resource type="Texture2D" path="res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/characters/{sheet_name}.png" id="{sheet_name}"]')
 lines.append('')
 for sheet_name,cell,prefix,durations,fps,loop in entries:
  for row,direction in enumerate(DIRS):
   for col,_ in enumerate(durations):
    lines += [f'[sub_resource type="AtlasTexture" id="{prefix}_{direction}_{col}"]',f'atlas = ExtResource("{sheet_name}")',f'region = Rect2({cell*col}, {cell*row}, {cell}, {cell})','']
 lines += ['[resource]', 'animations = [']
 for sheet_name,cell,prefix,durations,fps,loop in entries:
  for direction in DIRS:
   lines += ['{','"frames": [']
   for col,duration in enumerate(durations):
    lines += ['{',f'"duration": {duration}.0,',f'"texture": SubResource("{prefix}_{direction}_{col}")','},']
   lines += ['],',f'"loop": {str(loop).lower()},',f'"name": &"{prefix}_{direction}",',f'"speed": {fps}.0','},']
 lines += [']','']
 (OUT/filename).write_text('\n'.join(lines))
frames_resource('player_action_frames.tres', [('player_cast',18,'cast',[2,3,4,3],20,False),('player_hit',18,'hit',[1,2,2,2],20,False)])
frames_resource('rowan_talk_frames.tres', [('rowan_talk',16,'talk',[5,2,4,5],10,False)])
