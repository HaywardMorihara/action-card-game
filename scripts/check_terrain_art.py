#!/usr/bin/env python3
"""Verify material continuity and atlas layout for all terrain pairs."""
import json
from PIL import Image
from build_terrain_expansion import OUT, PAIRS, RGB, shape, MASKS

meta=json.loads((OUT/'atlas.json').read_text())
assert len(meta['mask_to_atlas'])==47 and set(meta['pairs'])==set(PAIRS)
for name,(fg,bg,_,_) in PAIRS.items():
 atlas=Image.open(OUT/(name+'.png')).convert('RGBA')
 assert atlas.size==(128,384),name
 for v in range(4):
  assert atlas.crop((112,(v*6+5)*16,128,(v*6+6)*16)).getbbox() is None,(name,v,'unused cell')
  for mask in MASKS:
   cx,cy=meta['mask_to_atlas'][str(mask)]; cy+=6*v; occupancy=shape(mask)
   for x,y in [(x,0) for x in range(16)]+[(x,15) for x in range(16)]+[(0,y) for y in range(16)]+[(15,y) for y in range(16)]:
    actual=atlas.getpixel((cx*16+x,cy*16+y)); expected=RGB[fg if occupancy[y][x] else bg]
    assert actual==expected,(name,mask,v,x,y,actual,expected)
print('PASS:',len(PAIRS),'terrain pairs, 47 masks, four variants, correct material on every boundary and blank unused cells')
