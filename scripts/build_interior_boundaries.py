#!/usr/bin/env python3
"""Author matching side/south walls for the 16px interior kit (Pillow)."""
from pathlib import Path
from PIL import Image, ImageDraw
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/interior_boundaries'
RES='res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/interior_boundaries/'
P=['#e4a672','#b86f50','#743f39','#3f2832','#9e2835','#e53b44','#fb922b','#ffe762','#63c64d','#327345','#193d3f','#4f6781','#afbfd2','#ffffff','#2ce8f4','#0484d1']

def tile():
 im=Image.new('RGBA',(16,16),(0,0,0,0));return im,ImageDraw.Draw(im)
def rect(d,box,c):d.rectangle(box,fill=P[c])

def side(right,connector=False):
 im,d=tile()
 # Four pixels face the room exactly where the Home side-wall collider lies;
 # outside the wall remains transparent instead of a wide blue floor band.
 if right:
  rect(d,(0,0,3,15),11);rect(d,(4,0,4,15),1)
  if connector:
   rect(d,(0,0,12,0),2);rect(d,(13,0,15,0),1)
 else:
  rect(d,(12,0,15,15),11);rect(d,(11,0,11,15),1)
  if connector:
   rect(d,(0,0,2,0),1);rect(d,(3,0,15,0),2)
 return im

def south_top(corner=None):
 im,d=tile();rect(d,(0,0,15,3),11);rect(d,(0,4,15,11),1);rect(d,(0,12,15,15),2)
 if corner=='left':
  for y in range(4):
   for x in range(11): im.putpixel((x,y),(0,0,0,0))
  rect(d,(11,0,11,3),1)
 if corner=='right':
  for y in range(4):
   for x in range(5,16): im.putpixel((x,y),(0,0,0,0))
  rect(d,(4,0,4,3),1)
 return im

def south_lower(corner=None):
 im,d=tile();rect(d,(0,0,15,3),2);rect(d,(0,4,15,7),1)
 return im

def door_top(right):
 im=south_top();d=ImageDraw.Draw(im);lo,hi=(0,12) if right else (3,15)
 rect(d,(lo,0,hi,11),1);rect(d,(lo,12,hi,15),0)
 return im

def door_bottom(right):
 im=south_lower();d=ImageDraw.Draw(im);lo,hi=(0,12) if right else (3,15)
 rect(d,(lo,0,hi,3),0)
 # Transparent space below the threshold lets the underlying exit show.
 for y in range(4,16):
  for x in range(lo,hi+1): im.putpixel((x,y),(0,0,0,0))
 return im

def build():
 OUT.mkdir(parents=True,exist_ok=True)
 # Linear cell indices correspond to atlas row-major coordinates (8 columns).
 cells=[side(False,True),side(False),south_top('left'),
        side(True,True),side(True),south_top('right'),
        south_top(),door_top(False),door_top(True),south_lower(),
        door_bottom(False),door_bottom(True),south_lower('left'),
        south_lower('right')]
 # Back wall middle cell connects the existing upper/lower back wall rows.
 mid,d=tile();rect(d,(0,0,15,15),11);cells.append(mid)
 atlas=Image.new('RGBA',(128,32),(0,0,0,0))
 for i,im in enumerate(cells):atlas.paste(im,((i%8)*16,(i//8)*16))
 atlas.save(OUT/'interior_boundaries.png')
 lines=['[gd_resource type="TileSet" load_steps=3 format=3]','',
        f'[ext_resource type="Texture2D" path="{RES}interior_boundaries.png" id="1"]','',
        '[sub_resource type="TileSetAtlasSource" id="Atlas"]','texture = ExtResource("1")','texture_region_size = Vector2i(16, 16)']
 for i in range(len(cells)):lines.append(f'{i%8}:{i//8}/0 = 0')
 lines+=['','[resource]','tile_size = Vector2i(16, 16)','sources/0 = SubResource("Atlas")','']
 (OUT/'InteriorBoundariesTileSet.tres').write_text('\n'.join(lines))
 print('Built interior boundaries in',OUT)
if __name__=='__main__':build()
