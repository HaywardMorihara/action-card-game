#!/usr/bin/env python3
"""Verify pixel format, grid dimensions and modular structure joins."""
from pathlib import Path
from PIL import Image
from build_structure_expansion import OUT, PAL

palette={tuple(bytes.fromhex(c[1:]))+(255,) for c in PAL}|{(0,0,0,0)}
sizes={
 'cliff_grass.png':(48,48),'cliff_cave.png':(48,48),'ruin_wall.png':(48,48),
 'ruin_stairs.png':(48,48),'cave_entrance.png':(48,48),'ruin_gate.png':(48,48),
 'ruin_columns.png':(32,32),'ruin_floor.png':(64,16),
}
for stem in ('cliff_grass','cliff_cave','ruin_wall'):
 for variant in (1,2): sizes[f'{stem}_alt{variant}.png']=(48,48)
for name,size in sizes.items():
 im=Image.open(OUT/name).convert('RGBA')
 assert im.size==size,(name,im.size)
 pixels = im.get_flattened_data() if hasattr(im, 'get_flattened_data') else im.getdata()
 assert set(pixels) <= palette,name
for stem in ('cliff_grass','cliff_cave','ruin_wall'):
 variants=[Image.open(OUT/(stem+s+'.png')).convert('RGBA') for s in ('','_alt1','_alt2')]
 for row in range(3):
  for a in variants:
   for b in variants:
    for left in range(3):
     for right in range(3):
      assert all(a.getpixel((left*16+15,row*16+y)) == b.getpixel((right*16,row*16+y)) for y in range(16)), (stem,row,left,right)
 # Top-to-middle and middle-to-bottom joins also agree for each column.
 for col in range(3):
  for a in variants:
   for b in variants:
    for row in (0,1):
     assert all(a.getpixel((col*16+x,row*16+15)) == b.getpixel((col*16+x,(row+1)*16)) for x in range(16)), (stem,col,row)
print('PASS: structure sizes, palette, horizontal and vertical 9-slice joins')
