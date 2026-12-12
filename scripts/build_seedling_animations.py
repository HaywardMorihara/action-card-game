#!/usr/bin/env python3
"""Create supplementary 16px seedling frames; Pillow required."""
from pathlib import Path
from PIL import Image, ImageDraw

OUT=Path(__file__).resolve().parents[1]/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/seedling'
OUT.mkdir(parents=True,exist_ok=True)
PALETTE={'g':'#63c64d','G':'#327345','d':'#193d3f','b':'#743f39','B':'#b86f50','Y':'#ffe762','O':'#fb922b','R':'#e53b44','W':'#ffffff'}
C={k:tuple(bytes.fromhex(v[1:]))+(255,) for k,v in PALETTE.items()}
DIRECTIONS=('down','left','right','up')
# Transcribed from the original seedling silhouette. The head and pot are
# separate layers so the existing idle pose stays recognizable in motion.
HEAD=['................','................','................','..g.............','...ggggggg..GGG.','...ggggggggGGG..','.....gggggggGG..','.....gggggggG...','.....gGGGGGg....','......GGGGG.....','......GGGGG.....','................','................','................','................','................']
POT=['................','................','................','................','................','................','................','................','................','................','.....b..........','....bbbbbbbb....','...bbBBBBBBbb...','....bBBBBBBb....','.....BBBBBB.....','................']

def raster(rows):
 assert len(rows)==16 and all(len(r)==16 for r in rows)
 im=Image.new('RGBA',(16,16))
 for y,row in enumerate(rows):
  for x,c in enumerate(row):
   if c!='.': im.putpixel((x,y),C[c])
 return im

def plant(facing,dx=0,dy=0,pot_y=0,eyes='open',pollen=0,flash=False,variant='green'):
 # Offset the crown toward the facing side without leaving the 16px cell.
 dx=max(-1,min(1,dx+({'left':-1,'right':1}.get(facing,0))))
 im=Image.new('RGBA',(16,16)); im.alpha_composite(raster(POT),(0,pot_y))
 h=raster(HEAD)
 if flash or variant=='amber':
  crown=C['R'] if flash and variant=='amber' else C['Y'] if flash else C['O']
  for yy in range(16):
   for xx in range(16):
    if h.getpixel((xx,yy))==C['g']: h.putpixel((xx,yy),crown)
 d=ImageDraw.Draw(h)
 if facing=='down': points=(7,10)
 elif facing=='left': points=(6,8)
 elif facing=='right': points=(9,11)
 else: points=()
 for x in points:
  if eyes=='open': d.point((x,7),fill=C['d'])
  else: d.point((x,7),fill=C['G'])
 im.alpha_composite(h,(dx,dy))
 if pollen:
  d=ImageDraw.Draw(im)
  points=[(3,2),(8,1),(13,2)] if pollen==1 else [(2,1),(7,2),(12,1)]
  d.point(points,fill=C['R'] if variant=='amber' else C['Y'])
 return im

def frame(action,phase,direction,variant='green'):
 def variant_plant(**kwargs): return plant(direction,variant=variant,**kwargs)
 if action=='idle':
  return variant_plant(dx=[0,0,0,0][phase],dy=[0,-1,0,1][phase])
 if action=='move':
  # Pot hops: stance, lift, opposite lean, lift with a different leaf lean.
  return variant_plant(dx=[-1,0,1,1][phase],dy=[0,-1,0,-1][phase],pot_y=[0,-1,0,-1][phase])
 if action=='attack':
  # The flecks communicate a release, not an implemented projectile.
  return variant_plant(dy=[0,2,-1,0,0][phase],eyes='squint' if phase in (1,2) else 'open',pollen=1 if phase==2 else 2 if phase==3 else 0)
 if action=='hit':
  return variant_plant(dx=[-1,1,0][phase],eyes='squint' if phase<2 else 'open',flash=phase==1)
 if action=='death':
  if phase==0:return variant_plant(eyes='squint')
  if phase==1:return variant_plant(dy=2,eyes='squint')
  if phase==2:
   # Drooping crown shrinks down toward its pot, feet remain on the same row.
   h=variant_plant(dy=2,eyes='squint');d=ImageDraw.Draw(h);d.rectangle((0,0,15,6),fill=(0,0,0,0));return h
  if phase==3:
   im=raster(POT);d=ImageDraw.Draw(im);d.point([(5,9),(8,8),(11,9)],fill=C['O' if variant=='amber' else 'g']);return im
  return Image.new('RGBA',(16,16))
 raise ValueError(action)

def sheet(name,count,variant='green'):
 im=Image.new('RGBA',(16*count,64))
 for row,direction in enumerate(DIRECTIONS):
  for col in range(count):im.alpha_composite(frame(name,col,direction,variant),(16*col,16*row))
 target=OUT if variant=='green' else OUT/'amber'
 target.mkdir(parents=True,exist_ok=True)
 im.save(target/('seedling_'+name+'.png'))

spec={'idle':(4,10,[2,2,2,2],True), 'move':(4,10,[1,1,1,1],True), 'attack':(5,20,[3,5,3,3,4],False), 'hit':(3,20,[2,2,3],False), 'death':(5,20,[3,4,4,5,2],False)}
for variant in ('green','amber'):
 for action,(count,_,_,_) in spec.items():sheet(action,count,variant)
# Binary-alpha white mask: draw below the plant and tint black at 50% opacity.
shadow=Image.new('RGBA',(16,16));d=ImageDraw.Draw(shadow)
d.line((4,15,11,15),fill=C['W']);shadow.save(OUT/'seedling_shadow.png')

# Named SpriteFrames for AnimatedSprite2D, kept independent of game scenes.
lines=['[gd_resource type="SpriteFrames" load_steps=90 format=3]','']
for name in spec:lines.append(f'[ext_resource type="Texture2D" path="res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/seedling/seedling_{name}.png" id="{name}"]')
lines.append('')
for name,(count,_,_,_) in spec.items():
 for row,direction in enumerate(DIRECTIONS):
  for col in range(count):
   lines += [f'[sub_resource type="AtlasTexture" id="{name}_{direction}_{col}"]',f'atlas = ExtResource("{name}")',f'region = Rect2({col*16}, {row*16}, 16, 16)','']
lines += ['[resource]','animations = [']
for name,(count,speed,durations,loop) in spec.items():
 for direction in DIRECTIONS:
  lines += ['{','"frames": [']
  for col in range(count):lines += ['{',f'"duration": {durations[col]}.0,',f'"texture": SubResource("{name}_{direction}_{col}")','},']
  lines += ['],',f'"loop": {str(loop).lower()},',f'"name": &"{name}_{direction}",',f'"speed": {speed}.0','},']
lines += [']','']
resource='\n'.join(lines)
(OUT/'seedling_frames.tres').write_text(resource)
amber=resource.replace('/expansion/seedling/seedling_', '/expansion/seedling/amber/seedling_')
(OUT/'amber'/'seedling_frames.tres').write_text(amber)
print('Built seedling sheets and SpriteFrames in',OUT)
