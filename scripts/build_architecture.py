#!/usr/bin/env python3
"""Draw modular 16px village and home/library architecture; requires Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw
P=['#e4a672','#b86f50','#743f39','#3f2832','#9e2835','#e53b44','#fb922b','#ffe762','#63c64d','#327345','#193d3f','#4f6781','#afbfd2','#ffffff','#2ce8f4','#0484d1']
OUT=Path(__file__).resolve().parents[1]/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/architecture'

def blank(size=(16,16)): return Image.new('RGBA',size,(0,0,0,0))
def rect(d,b,c):d.rectangle(b,fill=P[c])
def poly(d,xy,c):d.polygon(xy,fill=P[c])
def tile():
 im=blank(); return im,ImageDraw.Draw(im)
def atlas(tiles,cols,rows,name):
 im=blank((cols*16,rows*16))
 for (x,y),t in tiles.items():
  assert t.size==(16,16);im.paste(t,(x*16,y*16))
 im.save(OUT/name);return im

def roof(side,part):
 im,d=tile();lo=2 if side=='left' else 0;hi=13 if side=='right' else 15
 if part=='top':
  rect(d,(lo,0,hi,15),12);rect(d,(lo,0,hi,2),13)
  rect(d,(lo,13,hi,15),11)
 elif part=='body':
  rect(d,(lo,0,hi,15),12);rect(d,(lo,13,hi,15),11)
  # Quiet roof planes preserve the original pack's broad value masses.
 else:
  rect(d,(lo,0,hi,15),12);rect(d,(lo,8,hi,11),11);rect(d,(lo,12,hi,15),10)
 return im

def facade(side,lower=False,kind='plain'):
 im,d=tile();lo=2 if side=='left' else 0;hi=13 if side=='right' else 15
 rect(d,(lo,0,hi,15),4)
 if side=='left':rect(d,(2,0,4,15),2);rect(d,(4,0,4,15),1)
 if side=='right':rect(d,(11,0,13,15),2);rect(d,(11,0,11,15),1)
 if lower:
  rect(d,(lo,12,hi,15),2)
  for x1,x2 in [(1,4),(6,9),(11,14)]:rect(d,(max(lo,x1),13,min(hi,x2),14),1)
 if kind=='window_top':
  # Arched top, blue panes, and light masonry rather than a black outline.
  poly(d,[(3,7),(4,4),(6,2),(9,2),(11,4),(12,7),(12,15),(3,15)],12)
  poly(d,[(5,7),(6,4),(9,4),(10,6),(10,15),(5,15)],11)
  rect(d,(5,8,10,8),13);rect(d,(7,5,7,15),12)
 if kind=='window_bottom':
  rect(d,(3,0,12,9),12);rect(d,(5,0,10,7),11);rect(d,(7,0,7,7),12)
  rect(d,(5,4,10,4),13);rect(d,(2,9,13,10),0)
 if kind=='door_top':
  rect(d,(1,3,14,15),0);rect(d,(2,4,13,15),2);rect(d,(3,5,12,15),1)
  rect(d,(4,6,11,7),0);rect(d,(6,8,9,12),11);rect(d,(7,9,8,11),12)
 if kind=='door_bottom':
  rect(d,(1,0,14,13),0);rect(d,(2,0,13,12),2);rect(d,(3,0,12,11),1)
  rect(d,(10,4,11,5),7);rect(d,(1,13,14,15),12)
 if kind=='sign':
  rect(d,(5,2,10,3),0);rect(d,(3,4,12,10),1);rect(d,(4,5,11,9),0)
  rect(d,(6,6,9,8),13);rect(d,(7,7,8,7),11)
 return im

OUT.mkdir(parents=True,exist_ok=True)
ex={}
for i,part in enumerate(('top','body','eave')):
 for j,side in enumerate(('left','mid','right')):ex[(i*3+j,0)]=roof(side,part)
for x,side in enumerate(('left','mid','right')):
 ex[(x,1)]=facade(side);ex[(x,2)]=facade(side,True)
ex[(3,1)]=facade('mid',kind='window_top');ex[(3,2)]=facade('mid',True,'window_bottom')
ex[(4,1)]=facade('mid',kind='door_top');ex[(4,2)]=facade('mid',True,'door_bottom')
ex[(5,1)]=facade('mid',kind='sign');ex[(5,2)]=facade('mid',True)
exterior=atlas(ex,9,3,'exterior.png')

# Interior walls use contiguous base colors at left/right edges. Vertical posts
# act as physical corners. Floor planks share identical outer pixels per tile.
def wall(side,kind='plain',lower=False):
 im,d=tile();rect(d,(0,0,15,15),11)
 if lower: rect(d,(0,13,15,15),2)
 else: rect(d,(0,0,15,2),12)
 if side=='left':rect(d,(0,0,2,15),1);rect(d,(3,3,3,12),0)
 if side=='right':rect(d,(13,0,15,15),1);rect(d,(12,3,12,12),0)
 if kind=='window_top':
  rect(d,(4,7,11,15),12);rect(d,(5,8,10,15),15);rect(d,(7,8,7,15),13)
 if kind=='window_bottom':
  rect(d,(4,0,11,4),12);rect(d,(5,0,10,3),15);rect(d,(7,0,7,3),13);rect(d,(3,5,12,6),0)
 if kind=='door_top':
  rect(d,(1,3,14,15),0);rect(d,(2,4,13,15),1)
 if kind=='door_bottom':
  rect(d,(1,0,14,12),0);rect(d,(2,0,13,12),1);rect(d,(10,3,11,4),7);rect(d,(1,12,14,15),12)
 return im

def floor(typ,variant=0):
 im,d=tile()
 if typ=='wood':
  rect(d,(0,0,15,15),1)
  # Seams pass across both sides; rows and ends match the adjacent tile.
  rect(d,(0,7,15,7),2);rect(d,(0,15,15,15),2)
  for x,y in ([(7,0),(3,8),(11,8)] if not variant else [(3,0),(11,0),(7,8)]):rect(d,(x,y,x,y+6),2)
  for x,y in ([(2,3)] if not variant else [(9,11)]):rect(d,(x,y,x+2,y),0)
 elif typ=='stone':
  rect(d,(0,0,15,15),11);rect(d,(0,7,15,7),10);rect(d,(0,15,15,15),10)
  for x,y in [(7,0),(3,8),(11,8)]:rect(d,(x,y,x,y+6),10)
  for x,y in [(2,3),(10,4),(5,11)]:rect(d,(x,y,x+2,y),12)
 return im
intr={}
for x,side in enumerate(('left','mid','right')):
 intr[(x,0)]=wall(side);intr[(x,2)]=wall(side,lower=True)
intr[(3,0)]=wall('mid','window_top');intr[(3,2)]=wall('mid','window_bottom',True)
intr[(4,0)]=wall('mid','door_top');intr[(4,2)]=wall('mid','door_bottom',True)
intr[(0,1)]=floor('wood',0);intr[(1,1)]=floor('wood',1);intr[(2,1)]=floor('stone')
interior=atlas(intr,9,3,'interior.png')

# 32x32 bookshelf, 32x16 desk, 16x16 chair, 16x32 bed, 16x16 lamp.
# Bounds deliberately include transparency for compositing on floors/walls.
furn=blank((9*16,2*16));d=ImageDraw.Draw(furn)
# Bookshelf: two distinct shelves of irregular book heights and hues.
rect(d,(1,1,30,30),2);rect(d,(2,1,29,3),0);rect(d,(2,29,29,30),0)
for y in (5,17):
 rect(d,(2,y,29,y+9),1);rect(d,(2,y+10,29,y+11),0)
 for x,c,h in [(4,5,8),(7,11,7),(10,9,9),(13,0,7),(16,5,9),(19,11,7),(22,9,8),(25,6,7)]:rect(d,(x,y+9-h,x+1,y+8),c)
# desk from x32 to x63
rect(d,(33,6,62,11),0);rect(d,(34,7,61,9),1);rect(d,(34,12,37,15),2);rect(d,(58,12,61,15),2)
rect(d,(40,3,48,5),12);rect(d,(42,2,47,3),13)
# chair x64
rect(d,(67,3,76,7),1);rect(d,(68,4,75,6),0);rect(d,(66,8,77,11),1);rect(d,(67,12,68,14),2);rect(d,(75,12,76,14),2)
# bed 16x32 at x80
rect(d,(82,2,93,29),2);rect(d,(83,3,92,28),0);rect(d,(84,5,91,11),13);rect(d,(84,12,91,26),11)
rect(d,(84,12,91,13),12);rect(d,(82,28,93,30),1)
# little table lamp on transparent ground x96
rect(d,(102,10,105,13),1);rect(d,(100,14,107,15),2);poly(d,[(101,4),(106,4),(108,9),(99,9)],7);rect(d,(101,5,106,7),13)
furn.save(OUT/'furniture.png')

# An example building and room, assembled exclusively from the atlas cells.
def cell(src,c,r):return src.crop((16*c,16*r,16*c+16,16*r+16))
def put(dst,src,c,r,x,y):
 t=cell(src,c,r);dst.paste(t,(16*x,16*y),t)
example=Image.new('RGBA',(18*16,7*16),P[8])
# Exterior uses a seven-cell facade, expanded by repeating middle tiles.
for x in range(7):
 side=0 if x==0 else (2 if x==6 else 1)
 for y,base in enumerate((0,3,6)):put(example,exterior,base+side,0,x+1,y)
 for y in (1,2):
  col=side
  if x in (2,4):col=3
  if x==3:col=4
  put(example,exterior,col,y,x+1,y+2)
# Simple path to door.
d=ImageDraw.Draw(example);rect(d,(4*16,5*16,5*16-1,7*16-1),0)
# Room to the right: two-cell wall and clear baseboard above tiled floor.
for x in range(8):
 side=0 if x==0 else (2 if x==7 else 1)
 if x in (3,6):side=3
 put(example,interior,side,0,x+9,0)
 put(example,interior,side,2,x+9,1)
 for y in range(2,7):put(example,interior,(x+y)%2,1,x+9,y)
# Place shelf against the back wall; desk, chair, lamp and bed on the floor.
for y in range(2):
 for x in range(2):put(example,furn,x,y,10+x,y)
for x in range(2):put(example,furn,x+2,0,13+x,3)
put(example,furn,4,0,13,4)
for y in range(2):put(example,furn,5,y,16,y+2)
put(example,furn,6,0,12,3)
# Original player sprite in an 18px frame for a concrete scale comparison.
player_path=Path(__file__).resolve().parents[1]/'assets/art/asset_packs/rpg_asset_pack_v2.0/player/player-spritesheet.png'
player=Image.open(player_path).convert('RGBA').crop((0,0,18,18))
# Remove the original sprite's translucent shadow for an opaque-palette sample.
player.putalpha(player.getchannel('A').point(lambda alpha: 255 if alpha == 255 else 0))
example.paste(player,(4*16-1,5*16-1),player)
example.paste(player,(15*16-1,5*16-1),player)
example.save(OUT/'composition_example.png')
print('Built modular architecture in', OUT)
