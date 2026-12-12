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
 if action=='cast' and phase in (1,2):
  # A darker skin-shading row preserves hand contrast on the tan village path.
  d=ImageDraw.Draw(im)
  hand_rows={
   'down':[(2,3,8),(1,3,6)],
   'left':[(4,5,10),(1,3,10)],
   'right':[(12,13,10),(14,16,10)],
   'up':[(14,15,8),(14,16,6)],
  }
  x0,x1,y=hand_rows[direction][phase-1]
  d.line((x0,y,x1,y),fill=C['F'])
 elif action=='hit' and phase in (1,2):
  # Keep feet planted while the upper body recoils and settles.
  upper=im.crop((0,0,18,13 if phase==1 else 14)); lower=im.crop((0,14,18,18))
  if phase==1:
   # A brief warm hair/sleeve flash, using palette colors only.
   px=upper.load()
   for yy in range(upper.height):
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

def rowan_idle(direction,phase):
 im=rowan_pose(direction,0); d=ImageDraw.Draw(im)
 hand_y=11 if direction=='up' else 10
 if phase in (1,3):
  # Quiet breathing changes shoulders and hands while feet remain planted.
  d.point((5,hand_y),fill=C['L']);d.point((10,hand_y),fill=C['L'])
  d.point((5,hand_y+1),fill=C['B']);d.point((10,hand_y+1),fill=C['B'])
 if phase==2:
  if direction=='down': d.point([(6,5),(9,5)],fill=C['B'])
  elif direction=='left': d.point((5,4),fill=C['B'])
  elif direction=='right': d.point((10,4),fill=C['B'])
  else: d.point((4,2),fill=C['C'])
 return im

def rowan_walk(direction,phase):
 im=rowan_pose(direction,0)
 if phase in (1,3):
  # The upper body settles one pixel in passing while the feet stay grounded.
  upper=im.crop((0,0,16,12)); lower=im.crop((0,12,16,16))
  im=Image.new('RGBA',(16,16)); im.alpha_composite(upper,(0,1)); im.alpha_composite(lower,(0,12))
 d=ImageDraw.Draw(im)
 # A shared ground line at y=14 keeps contact stable across views.
 d.rectangle((3,12,12,14),fill=(0,0,0,0))
 d.rectangle((6,12,9,12),fill=C['M'])
 if phase==0:
  d.rectangle((5,13,6,13),fill=C['M']);d.rectangle((8,13,9,13),fill=C['I'])
  d.rectangle((3,14,6,14),fill=C['C']);d.rectangle((9,14,10,14),fill=C['C']);d.point((3,13),fill=C['I'])
 elif phase==2:
  d.rectangle((6,13,7,13),fill=C['I']);d.rectangle((9,13,10,13),fill=C['M'])
  d.rectangle((5,14,6,14),fill=C['C']);d.rectangle((9,14,12,14),fill=C['C']);d.point((12,13),fill=C['I'])
 elif phase==1:
  d.rectangle((6,13,7,13),fill=C['M']);d.rectangle((9,13,9,13),fill=C['I'])
  d.rectangle((5,14,7,14),fill=C['C']);d.rectangle((9,14,10,14),fill=C['C'])
 else:
  d.rectangle((6,13,6,13),fill=C['I']);d.rectangle((8,13,9,13),fill=C['M'])
  d.rectangle((5,14,6,14),fill=C['C']);d.rectangle((8,14,10,14),fill=C['C'])
 # Alternating hands keep the stride readable without disconnected limbs.
 hand_y=(11 if direction=='up' else 10)+(1 if phase in (1,3) else 0)
 d.point([(5,hand_y),(10,hand_y)],fill=C['L'])
 if phase in (0,1):
  d.point((5,hand_y-1),fill=C['B']);d.point((10,hand_y+1),fill=C['B'])
 else:
  d.point((5,hand_y+1),fill=C['B']);d.point((10,hand_y-1),fill=C['B'])
 return im

sheet('rowan_idle',16,rowan_idle)
sheet('rowan_walk',16,rowan_walk)
frames_resource('rowan_motion_frames.tres', [('rowan_idle',16,'idle',[5,5,1,5],10,True),('rowan_walk',16,'walk',[3,3,3,3],20,True)])

# A single optional AnimatedSprite2D resource for migration away from the
# current Sprite2D/AnimationPlayer, referencing original art in place.
def player_complete():
 orig={
  'idle_down':([0,1,2,1,2,3,4,5,2,3,4,5],[0,.5,1,1.5,2.2,2.3,2.4,2.5,2.6,3.2,3.3,3.4],3.5,True),
  'idle_left':([22,23,22,23,22,24,25,24,22,24,25,24],[0,.5,1,1.5,2.2,2.3,2.4,2.5,2.6,3.2,3.3,3.4],3.5,True),
  'idle_right':([26,27,26,27,26,28,29,28,26,28,29,28],[0,.5,1,1.5,2.2,2.30854,2.4,2.50854,2.6,3.20854,3.3,3.40854],3.5,True),
  'idle_up':([18,30,18,30],[0,.5,1,1.5],2,True),
  'walk_down':([15,16,17,14],[0,.2,.4,.6],.8,True),
  'walk_left':([7,8,9,6],[0,.2,.4,.6],.8,True),
  'walk_right':([11,12,13,10],[0,.2,.4,.6],.8,True),
  'walk_up':([19,20,21,18],[0,.2,.4,.6],.8,True),
  # The original last key is at 1.0s. Add a 0.1s hold to retain that image.
  'death':([31,32,33,34,35,36,37,38,39,40],[0,.1,.2,.3,.4,.5,.7,.8,.9,1],1.1,False),
 }
 used=sorted({i for frames,_,_,_ in orig.values() for i in frames})
 lines=[f'[gd_resource type="SpriteFrames" load_steps={1+3+len(used)+32} format=3]','',
        '[ext_resource type="Texture2D" path="res://assets/art/asset_packs/rpg_asset_pack_v2.0/player/player-spritesheet.png" id="original"]']
 for act in ('cast','hit'):
  lines.append(f'[ext_resource type="Texture2D" path="res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/characters/player_{act}.png" id="{act}"]')
 lines.append('')
 for i in used:
  lines += [f'[sub_resource type="AtlasTexture" id="original_{i}"]','atlas = ExtResource("original")',f'region = Rect2({i*18}, 0, 18, 18)','']
 for action in ('cast','hit'):
  for y,direction in enumerate(DIRS):
   for x in range(4):
    lines += [f'[sub_resource type="AtlasTexture" id="{action}_{direction}_{x}"]',f'atlas = ExtResource("{action}")',f'region = Rect2({x*18}, {y*18}, 18, 18)','']
 lines += ['[resource]', 'animations = [']
 for name,(indices,times,length,loop) in orig.items():
  duration=[round((times[i+1] if i+1<len(times) else length)-t,5) for i,t in enumerate(times)]
  assert all(d>0 for d in duration)
  lines += ['{','"frames": [']
  for i,d in zip(indices,duration): lines += ['{',f'"duration": {d},',f'"texture": SubResource("original_{i}")','},']
  lines += ['],',f'"loop": {str(loop).lower()},',f'"name": &"{name}",','"speed": 1.0','},']
 for action,durations in [('cast',[.10,.15,.20,.15]),('hit',[.05,.10,.10,.10])]:
  for direction in DIRS:
   lines += ['{','"frames": [']
   for i,d in enumerate(durations): lines += ['{',f'"duration": {d},',f'"texture": SubResource("{action}_{direction}_{i}")','},']
   lines += ['],','"loop": false,',f'"name": &"{action}_{direction}",','"speed": 1.0','},']
 lines += [']','']
 (OUT/'player_complete_frames.tres').write_text('\n'.join(lines))
player_complete()

# White palette mask for an optional independent action shadow. With a black
# 50%-opacity modulate and the actor in front, it reproduces the original
# neutral frames' baked floor shadows without partial alpha in this PNG.
shadow=Image.new('RGBA',(18,18)); d=ImageDraw.Draw(shadow)
d.point([(6,14),(11,14)],fill=C['H'])
d.rectangle((4,15,13,16),fill=C['H'])
d.rectangle((6,17,11,17),fill=C['H'])
shadow.save(OUT/'player_action_shadow.png')
# Rowan's original back-facing NPC likewise bakes a small half-opacity shadow.
# This mask works with the separately rendered directional/talk/motion art.
shadow=Image.new('RGBA',(16,16));d=ImageDraw.Draw(shadow)
d.rectangle((5,14,10,14),fill=C['H'])
d.rectangle((6,15,9,15),fill=C['H'])
shadow.save(OUT/'rowan_shadow.png')
