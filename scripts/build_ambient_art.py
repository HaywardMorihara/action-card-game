#!/usr/bin/env python3
"""Build seamless water and transparent ambient 16px animation loops."""
from pathlib import Path
from PIL import Image, ImageDraw
P=['#e4a672','#b86f50','#743f39','#3f2832','#9e2835','#e53b44','#fb922b','#ffe762','#63c64d','#327345','#193d3f','#4f6781','#afbfd2','#ffffff','#2ce8f4','#0484d1']
OUT=Path(__file__).resolve().parents[1]/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/ambient'
OUT.mkdir(parents=True,exist_ok=True)

def sheet(name, frames):
 s=Image.new('RGBA',(16*len(frames),16),(0,0,0,0))
 for i,im in enumerate(frames):s.paste(im,(16*i,0))
 s.save(OUT/(name+'.png'))

def water(frame):
 # Fixed border allows any neighboring frames to meet with the same color.
 im=Image.new('RGBA',(16,16),P[15]);d=ImageDraw.Draw(im)
 for x,y,length in [(2,4,4),(8,9,4),(3,12,3)]:
  off=[0,1,2,1][frame];x=min(x+off,13-length)
  d.line((x,y,x+length,y),fill=P[14]); d.point((x+1,y+1),fill=P[11])
 return im

def grass(frame):
 im=Image.new('RGBA',(16,16));d=ImageDraw.Draw(im)
 # Each tuft bends around a stable root; transparent surroundings can overlay
 # any matching grass tile. Three organic clumps fill a 16-pixel cell.
 sway=[0,1,0,-1][frame]
 for x,y in [(3,12),(9,14),(13,7)]:
  d.line((x,y,x,y-3),fill=P[9]);d.line((x,y-1,x-2+sway,y-4),fill=P[9]);d.line((x,y-1,x+2+sway,y-5),fill=P[9]);
  d.point((x+2+sway,y-5),fill=P[7])
 return im

def reeds(frame):
 im=Image.new('RGBA',(16,16));d=ImageDraw.Draw(im);sway=[0,1,0,-1][frame]
 for x,y,height in [(4,14,9),(8,14,12),(12,14,8)]:
  d.line((x,y,x+sway,y-height),fill=P[8]);
  d.line((x+sway,y-height,x+sway,y-height+2),fill=P[6]);
  d.line((x,y-2,x-2+sway,y-5),fill=P[9])
 return im

def leaf(frame):
 im=Image.new('RGBA',(16,16));d=ImageDraw.Draw(im)
 for x,y,c in [(2,1,6),(10,6,5),(5,11,7)]:
  x=(x+frame)%16;y=(y+frame)%16
  d.point((x,y),fill=P[c]);d.point(((x+1)%16,(y+1)%16),fill=P[c])
 return im

def snow(frame):
 im=Image.new('RGBA',(16,16));d=ImageDraw.Draw(im)
 for x,y in [(2,1),(11,4),(7,10),(14,14)]:
  y=(y+frame)%16
  d.point((x,y),fill=P[13]);
  d.point(((x+1)%16,y),fill=P[11])
 return im

def fireflies(frame):
 im=Image.new('RGBA',(16,16));d=ImageDraw.Draw(im)
 for idx,(x,y) in enumerate([(3,3),(11,5),(6,11)]):
  x=min(15,x+([0,1,1,0][frame] if idx%2 else [0,0,1,1][frame]))
  d.point((x,y),fill=P[7]);d.point(((x+1)%16,y),fill=P[2]);
  if (frame+idx)%3==0 and y<15:d.point((x,y+1),fill=P[13])
 return im
for name,fn,count in [('water_loop',water,4),('grass_wind',grass,4),('marsh_reeds',reeds,4),('autumn_leaves',leaf,16),('snowfall',snow,16),('fireflies',fireflies,4)]:sheet(name,[fn(i) for i in range(count)])
print('Built ambient loops in',OUT)
