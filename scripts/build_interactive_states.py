#!/usr/bin/env python3
"""Build optional overlays for existing playmat and pickup events; Pillow required."""
from pathlib import Path
import json
from PIL import Image, ImageDraw

ROOT=Path(__file__).resolve().parents[1]
PACK='assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/interactive_states'
OUT=ROOT/PACK
P=['#e4a672','#b86f50','#743f39','#3f2832','#9e2835','#e53b44','#fb922b','#ffe762','#63c64d','#327345','#193d3f','#4f6781','#afbfd2','#ffffff','#2ce8f4','#0484d1']
OUT.mkdir(parents=True,exist_ok=True)

def image(size):return Image.new('RGBA',size,(0,0,0,0))
def dot(d,xy,c):d.point(xy,fill=P[c])
def rect(d,xy,c):d.rectangle(xy,fill=P[c])
def line(d,xy,c,w=1):d.line(xy,fill=P[c],width=w)
def sheet(name,frames):
 w,h=frames[0].size; out=image((len(frames)*w,h))
 for i,f in enumerate(frames):
  assert f.size==(w,h);out.paste(f,(w*i,0))
 out.save(OUT/(name+'.png'))

# Each overlay is centered over an original 24x13 mat. The extra four pixels
# on each side allow focus marks to sit outside the mat without hiding cards.
def focus(n):
 im=image((32,21));d=ImageDraw.Draw(im)
 for x,y in [(2,6),(29,6),(2,14),(29,14)]:
  # Dark and light components retain contrast on both snow and forest.
  dot(d,[(x,y-1),(x,y+1)],9)
  dot(d,[(x-1,y),(x+1,y)],7)
  dot(d,(x,y),[8,13,7,13][n])
 return im
sheet('playmat_focus',[focus(i) for i in range(4)])

def save(n):
 im=image((32,21));d=ImageDraw.Draw(im)
 # Stage a check after save_complete: draw-in, full, hold, small glint, clear.
 if n==0:
  line(d,[(12,2),(16,6)],9,2)
 elif n in (1,2):
  line(d,[(12,2),(16,6)],9,2)
  line(d,[(16,6),(23,0)],7,2)
  line(d,[(21,1),(23,0)],9,2)
  if n==2:dot(d,[(10,1),(24,2),(20,7)],13)
 elif n==3:
  dot(d,[(15,3),(16,3),(17,3),(16,2),(16,4),(22,1)],7)
 return im
sheet('playmat_saved',[save(i) for i in range(5)])

def shuffle(n):
 im=image((32,21));d=ImageDraw.Draw(im)
 # Little moving card and arrow below mat; the UI text names the operation.
 x=[7,11,15,19,22][n]
 rect(d,(x,17,x+2,19),13);rect(d,(x+1,18,x+1,18),6)
 if n<4:
  rect(d,(x+4,18,x+6,18),7);dot(d,[(x+6,17),(x+6,19)],7)
 return im
sheet('playmat_shuffle',[shuffle(i) for i in range(5)])

def collect(n):
 im=image((16,16));d=ImageDraw.Draw(im)
 if n==0:
  rect(d,(7,6,8,9),13);rect(d,(6,7,9,8),13)
 elif n==1:
  rect(d,(6,5,9,10),7);rect(d,(5,6,10,9),7);rect(d,(7,6,8,9),13)
 elif n==2:
  dot(d,[(4,4),(11,4),(4,11),(11,11)],7);rect(d,(7,3,8,5),13);rect(d,(3,7,5,8),13);rect(d,(10,7,12,8),13);rect(d,(7,10,8,12),13)
 elif n==3:
  dot(d,[(2,3),(13,3),(3,12),(12,12),(8,1)],7)
 return im
sheet('pickup_collect',[collect(i) for i in range(5)])

def lantern(n):
 im=image((16,16));d=ImageDraw.Draw(im)
 # New pumpkin silhouette and face, drawn independently of the game-only frame.
 rect(d,(7,2,8,4),2);rect(d,(8,1,9,2),1)
 rect(d,(5,5,10,5),1);rect(d,(3,6,12,11),1)
 rect(d,(4,6,11,12),6);rect(d,(5,5,10,5),6)
 rect(d,(5,12,10,13),6);rect(d,(4,7,4,10),0)
 c=[7,7,0,7][n]
 rect(d,(5,7,6,8),c);rect(d,(9,7,10,8),c)
 rect(d,(6,10,9,10),c);dot(d,[(5,9),(10,9)],c)
 if n==1:dot(d,[(7,9),(8,9)],7)
 if n==3:dot(d,[(7,11),(8,11)],6)
 return im
sheet('jack_o_lantern_flicker',[lantern(i) for i in range(4)])

specs=[
 {'name':'playmat_focus','sheet':'playmat_focus','size':[32,21],'frames':4,'seconds':0.2,'loop':True},
 {'name':'playmat_saved','sheet':'playmat_saved','size':[32,21],'frames':5,'seconds':0.14,'loop':False},
 {'name':'playmat_shuffle','sheet':'playmat_shuffle','size':[32,21],'frames':5,'seconds':0.1,'loop':False},
 {'name':'pickup_collect','sheet':'pickup_collect','size':[16,16],'frames':5,'seconds':0.1,'loop':False},
 {'name':'jack_o_lantern_flicker','sheet':'jack_o_lantern_flicker','size':[16,16],'frames':4,'seconds':0.15,'durations':[1.0,0.5,2.5,1.0],'loop':True},
]
lines=[f'[gd_resource type="SpriteFrames" load_steps={1+len(specs)+sum(s["frames"] for s in specs)} format=3]','']
for s in specs:lines.append(f'[ext_resource type="Texture2D" path="res://{PACK}/{s["sheet"]}.png" id="{s["name"]}"]')
lines.append('')
for s in specs:
 w,h=s['size']
 for i in range(s['frames']):
  lines += [f'[sub_resource type="AtlasTexture" id="{s["name"]}_{i}"]',f'atlas = ExtResource("{s["name"]}")',f'region = Rect2({w*i}, 0, {w}, {h})','']
lines += ['[resource]','animations = [']
for s in specs:
 lines += ['{','"frames": [']
 for i in range(s['frames']):
  duration=s.get('durations',[1.0]*s['frames'])[i]
  lines += ['{',f'"duration": {duration},',f'"texture": SubResource("{s["name"]}_{i}")','},']
 lines += ['],',f'"loop": {str(s["loop"]).lower()},',f'"name": &"{s["name"]}",',f'"speed": {1/s["seconds"]:.12g}','},']
lines += [']','']
(OUT/'sprite_frames.tres').write_text('\n'.join(lines))
(OUT/'manifest.json').write_text(json.dumps({'sets':specs},indent=2)+'\n')
print('Built interactive-state sheets and SpriteFrames in',OUT)
