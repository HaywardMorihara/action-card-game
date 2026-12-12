#!/usr/bin/env python3
"""Generate down/up boss art and a backward-compatible directional resource."""
from pathlib import Path
from PIL import Image
OUT=Path(__file__).resolve().parents[1]/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/boss'
OUT.mkdir(parents=True,exist_ok=True)
C={'R':(229,59,68,255),'O':(251,146,43,255),'E':(63,40,50,255),'Y':(255,231,98,255)}
# Hand-drawn 16px silhouettes enlarged 5x, preserving the original boss's
# red mass and orange highlight. Existing side animations are not modified.
regular=['................','................','................','................','......RRRR......','....RRRRRRRR....','...RROORRRRRR...','...RORRRRRRRR...','..RRRRRRERRERR..','..RRRRRRERRERR..','..RRRRRRRRRRRR..','..RRRRRRRRRRRR..','..RRRRRRRRRRRR..','..RRRRRRRRRRRR..','...RRRRRRRRRR...','................']
breathe=['................','................','................','......RRRR......','.....RRRRRR.....','....RRORRRRR....','...RRORRRRRRR...','...RORRRERRER...','...RRRRRERRER...','...RRRRRRRRRR...','...RRRRRRRRRR...','...RRRRRRRRRR...','...RRRRRRRRRR...','...RRRRRRRRRR...','....RRRRRRRR....','................']
compressed=['................','................','................','................','................','................','................','.....RRRRRR.....','...RRRRRRRRRR...','..RROOORRRRRRR..','.RRORRRRERRERRR.','.RRRRRRRERRERRR.','.RRRRRRRRRRRRRR.','.RRRRRRRRRRRRRR.','..RRRRRRRRRRRR..','................']
windup=['................','................','................','................','................','................','................','....RRRRRRRR....','..RRRRRRRRRRRR..','.RROOORRRRRRRRR.','.RORRRRREERREER.','.RRRRRRRRRRRRRR.','.RRRRRRRRRRRRRR.','.RRRRRRRRRRRRRR.','..RRRRRRRRRRRR..','................']
rising=['................','......RRRR......','.....RRRRRR.....','....RRORRRRR....','...RRORRERRER...','...RORRRERRER...','...RRRRRRRRRR...','...RRRRRRRRRR...','...RRRRRRRRRR...','...RRRRRRRRRR...','....RRRRRRRR....','....RRRRRRRR....','.....RRRRRR.....','.....RRRRRR.....','................','................']
impact=['................','................','................','................','................','................','................','.....RRRRRR.....','....RRRRRRRR....','..RRRRRRRRRRRR..','.RROOOORRRRRRRR.','.RRRRRRREERREER.','.RRRRRRRRRRRRRR.','.RRRRRRRRRRRRRR.','..RRRRRRRRRRRR..','................']
hurt=['................','................','................','................','.....RRRRRR.....','...RRRRRRRRRR...','..RROORRRRRRRR..','..RORRRRRRRRRR..','.RRRRRRREERREER.','.RRRRRRRRRRRRRR.','.RRRRRRRRRRRRRR.','.RRRRRRRRRRRRRR.','.RRRRRRRRRRRRRR.','.RRRRRRRRRRRRRR.','..RRRRRRRRRRRR..','................']
flash=[r.translate(str.maketrans({'R':'O','O':'Y'})) for r in regular]
flatten=['................','................','................','................','................','................','................','................','................','................','................','..RRRRRRRRRRRR..','.RROOORREEERREE.','.RRRRRRRRRRRRRR.','..RRRRRRRRRRRR..','................']
puddle=['................','................','................','................','................','................','................','................','................','................','................','................','................','...RRRRRRRRRR...','...RRRRRRRRRR...','................']
vanish=['................']*16
spec={'idle':([regular,breathe,regular,breathe],[.2,.2,.2,.2],True),
      'move':([compressed,rising,impact,regular],[.15,.15,.15,.15],True),
      'attack':([compressed,windup,rising,impact,regular],[.25,.35,.15,.15,.20],False),
      'hit':([hurt,flash,regular],[.12,.10,.18],False),
      'death':([hurt,compressed,flatten,puddle,vanish],[.15,.20,.20,.25,.10],False)}

def facing(rows,direction):
 assert len(rows)==16 and all(len(r)==16 for r in rows)
 mat=[list(r) for r in rows]
 eyes=[(x,y) for y,row in enumerate(mat) for x,c in enumerate(row) if c=='E']
 body='O' if any('Y' in row for row in rows) else 'R'
 for x,y in eyes:mat[y][x]=body
 if direction=='down' and eyes:
  ys=sorted({y for _,y in eyes})
  # Eyes are centered on the body, unlike the supplied side-facing sprite.
  for y in ys:
   for x in (6,9):
    if mat[y][x] in ('R','O'):mat[y][x]='E'
 im=Image.new('RGBA',(16,16))
 for y,row in enumerate(mat):
  for x,c in enumerate(row):
   if c!='.':im.putpixel((x,y),C[c])
 return im.resize((80,80),Image.Resampling.NEAREST)

for action,(frames,_,_) in spec.items():
 out=Image.new('RGBA',(80*len(frames),160))
 for row,direction in enumerate(('down','up')):
  for col,pose in enumerate(frames):out.paste(facing(pose,direction),(80*col,80*row))
 out.save(OUT/f'boss_vertical_{action}.png')

side={'idle':([f'original_{i}' for i in [15,16,17,18]],[.2]*4,True),
      'move':([f'original_{i}' for i in range(17)],[.05]*17,True),
      'attack':([f'side_attack_{i}' for i in range(5)],[.25,.35,.15,.15,.2],False),
      'hit':([f'side_hit_{i}' for i in range(3)],[.12,.10,.18],False),
      'death':([f'side_death_{i}' for i in range(5)],[.15,.2,.2,.25,.1],False)}
ext={'original':'entities/monsters/bosses/boss-blob.png'}
for action in ('attack','hit','death'):ext['side_'+action]=f'expansion/boss/boss_{action}.png'
for action in spec:ext['vertical_'+action]=f'expansion/boss/boss_vertical_{action}.png'
# Atlas definitions: 19 original, 13 side action, 42 vertical frames.
lines=['[gd_resource type="SpriteFrames" load_steps=84 format=3]','']
for id,path in ext.items():lines.append(f'[ext_resource type="Texture2D" path="res://assets/art/asset_packs/rpg_asset_pack_v2.0/{path}" id="{id}"]')
lines.append('')
for i in range(19):lines += [f'[sub_resource type="AtlasTexture" id="original_{i}"]','atlas = ExtResource("original")',f'region = Rect2({80*i}, 0, 80, 80)','']
for action in ('attack','hit','death'):
 for i in range(len(side[action][0])):lines += [f'[sub_resource type="AtlasTexture" id="side_{action}_{i}"]',f'atlas = ExtResource("side_{action}")',f'region = Rect2({80*i}, 0, 80, 80)','']
for action,(poses,_,_) in spec.items():
 for row,direction in enumerate(('down','up')):
  for i in range(len(poses)):lines += [f'[sub_resource type="AtlasTexture" id="{action}_{direction}_{i}"]',f'atlas = ExtResource("vertical_{action}")',f'region = Rect2({80*i}, {80*row}, 80, 80)','']
lines += ['[resource]','animations = [']
for action,(poses,durations,loop) in spec.items():
 for direction in ('down','left','right','up'):
  if direction in ('left','right'): refs,ds,lp=side[action]
  else: refs=[f'{action}_{direction}_{i}' for i in range(len(poses))];ds=durations;lp=loop
  lines += ['{','"frames": [']
  for ref,d in zip(refs,ds):lines += ['{',f'"duration": {d},',f'"texture": SubResource("{ref}")','},']
  lines += ['],',f'"loop": {str(lp).lower()},',f'"name": &"{action}_{direction}",','"speed": 1.0','},']
lines += [']','']
(OUT/'boss_directional_frames.tres').write_text('\n'.join(lines))
print('Built vertical boss sheets and directional SpriteFrames in',OUT)
