#!/usr/bin/env python3
"""Check interior atlas palette, room joins and the two-cell exit opening."""
from PIL import Image
from build_interior_boundaries import ROOT, OUT, P

a=Image.open(OUT/'interior_boundaries.png').convert('RGBA')
b=Image.open(ROOT/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/architecture/interior.png').convert('RGBA')
assert a.size==(128,32)
palette={tuple(bytes.fromhex(c[1:]))+(255,) for c in P}|{(0,0,0,0)}
assert {c for _,c in a.getcolors(257)} <= palette

def cell(index):return a.crop(((index%8)*16,(index//8)*16,(index%8+1)*16,(index//8+1)*16))
def orig(col,row):return b.crop((col*16,row*16,col*16+16,row*16+16))
def edge(im,direction):
 if direction=='N':return tuple(im.getpixel((x,0)) for x in range(16))
 if direction=='S':return tuple(im.getpixel((x,15)) for x in range(16))
 if direction=='W':return tuple(im.getpixel((0,y)) for y in range(16))
 return tuple(im.getpixel((15,y)) for y in range(16))
def join(x,dx,y,dy): assert edge(x,dx)==edge(y,dy),(dx,dy)
for col,connector,repeat,corner in [(0,0,1,2),(2,3,4,5)]:
 join(orig(col,2),'S',cell(connector),'N')
 join(cell(connector),'S',cell(repeat),'N');join(cell(repeat),'S',cell(repeat),'N')
 join(cell(repeat),'S',cell(corner),'N')
for left,right in [(2,6),(6,6),(6,7),(7,8),(8,6),(6,5),(12,9),(9,9),(9,10),(10,11),(11,9),(9,13)]:join(cell(left),'E',cell(right),'W')
for top,bottom in [(2,12),(6,9),(7,10),(8,11),(5,13)]:join(cell(top),'S',cell(bottom),'N')
join(orig(1,0),'S',cell(14),'N');join(cell(14),'S',orig(1,2),'N')
# Two lower exit cells expose 26 adjacent transparent pixels (x=3..28)
# over their lower 12 rows; the centered 10px player capsule has clearance.
for y in range(4,16):
 alpha=[cell(10).getpixel((x,y))[3] for x in range(16)]+[cell(11).getpixel((x,y))[3] for x in range(16)]
 if y < 8:
  assert alpha[:3]==[255]*3 and alpha[3:29]==[0]*26 and alpha[29:]==[255]*3
 else:
  assert alpha==[0]*32
assert cell(15).getbbox() is None
print('PASS: 15 cells, Endesga palette, back/side/south/door joins and 26px exit opening')
