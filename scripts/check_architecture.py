#!/usr/bin/env python3
"""Check documented architecture-cell joins and pixel format."""
from pathlib import Path
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/architecture'
P=('e4a672','b86f50','743f39','3f2832','9e2835','e53b44','fb922b','ffe762','63c64d','327345','193d3f','4f6781','afbfd2','ffffff','2ce8f4','0484d1')
palette={tuple(bytes.fromhex(x))+(255,) for x in P}|{(0,0,0,0)}
expected={'exterior.png':(144,48),'interior.png':(144,48),'furniture.png':(144,32),'composition_example.png':(288,112)}
images={}
for name,size in expected.items():
 im=Image.open(ROOT/name).convert('RGBA');images[name]=im
 assert im.size==size,(name,im.size)
 pixels=im.get_flattened_data() if hasattr(im,'get_flattened_data') else im.getdata()
 assert set(pixels)<=palette,name

def hjoin(im,a,b,row):
 assert all(im.getpixel((a*16+15,row*16+y)) == im.getpixel((b*16,row*16+y)) for y in range(16)),(a,b,row)
def vjoin(im,col,top,bottom):
 assert all(im.getpixel((col*16+x,top*16+15)) == im.getpixel((col*16+x,bottom*16)) for x in range(16)),(col,top,bottom)
ex=images['exterior.png']
for start in (0,3,6):
 for a,b in ((start,start+1),(start+1,start+1),(start+1,start+2)):hjoin(ex,a,b,0)
for row in (1,2):
 for a,b in ((0,1),(1,1),(1,2),(1,3),(3,1),(1,4),(4,1),(1,5),(5,1)):hjoin(ex,a,b,row)
for col in (0,1,2,3,4,5):vjoin(ex,col,1,2)
intr=images['interior.png']
for row in (0,2):
 for a,b in ((0,1),(1,1),(1,2),(1,3),(3,1),(1,4),(4,1)):hjoin(intr,a,b,row)
for col in (0,1,2,3,4):vjoin(intr,col,0,2)
for a in (0,1):
 for b in (0,1):hjoin(intr,a,b,1)
print('PASS: architecture dimensions, palette, facade/roof joins, openings and floor variants')
