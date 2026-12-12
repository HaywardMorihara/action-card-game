#!/usr/bin/env python3
"""Check actual 16px terrain joins, ground strips and 47-mask geometry."""
import json
from PIL import Image
from build_terrain_expansion import OUT, PAIRS, RGB, MASKS, draw, mask_at, normalize, shape

BACKGROUND = {'grass_earth':'earth','autumn_earth':'earth','snow_earth':'earth',
 'grass_stone':'stone','cave_stone':'stone','water_sand':'sand',
 'water_stone':'stone','forest_earth':'earth','marsh_water':'marshwater',
 'water_grass':'grass','snow_stone':'stone','lava_cave':'cave'}
FOREGROUND = {'grass_earth':'grass','autumn_earth':'autumn','snow_earth':'snow',
 'grass_stone':'grass','cave_stone':'cave','water_sand':'water',
 'water_stone':'water','forest_earth':'forest','marsh_water':'forest',
 'water_grass':'water','snow_stone':'snow','lava_cave':'lava'}

# Assert exact shape rotation and reflection for every canonical neighborhood.
# A diagonal is relevant only when both adjacent cardinal neighbors exist.
for raw in range(256):
 assert normalize(normalize(raw)) == normalize(raw)
 mask=normalize(raw); orig=shape(mask)
 rotated_mask=((mask << 2) & 255) | (mask >> 6)
 rotated=shape(rotated_mask)
 assert all(rotated[y][x] == orig[15-x][y] for y in range(16) for x in range(16)), ('rotation',mask)
 reflected_mask = sum(bit for source,bit in [(1,1),(2,128),(4,64),(8,32),(16,16),(32,8),(64,4),(128,2)] if mask & source)
 reflected=shape(reflected_mask)
 assert all(reflected[y][x] == orig[y][15-x] for y in range(16) for x in range(16)), ('reflection',mask)
for diag,a,b in [(2,1,4),(8,4,16),(32,16,64),(128,64,1)]:
 absent=shape(a|b); present=shape(a|b|diag)
 assert sum(absent[y][x] != present[y][x] for y in range(16) for x in range(16)) == 6, ('corner',diag)

# Enumerate every 12-cell patch surrounding two neighboring foreground or
# background cells, in both orientations. Collect unique valid mask pairs.
def valid_pairs(horizontal):
 cells_all=[(x,y) for y in range(3 if horizontal else 4) for x in range(4 if horizontal else 3)]
 first=(1,1); second=(2,1) if horizontal else (1,2)
 pairs=set()
 for bits in range(1<<12):
  cells={p for i,p in enumerate(cells_all) if bits & (1<<i)}
  pairs.add(tuple(mask_at(cells,*p) if p in cells else None for p in (first,second)))
 return pairs

horizontal=valid_pairs(True);vertical=valid_pairs(False)
meta=json.loads((OUT/'atlas.json').read_text())
expected_mask_coords={str(m):[i%8,i//8] for i,m in enumerate(MASKS)}
assert meta['mask_to_atlas'] == expected_mask_coords
assert meta['cell_size'] == [16,16] and meta['columns'] == 8 and meta['rows'] == 24
assert meta['variant_count'] == 4 and meta['rows_per_variant'] == 6
assert meta['bit_order'] == dict(zip(['N','NE','E','SE','S','SW','W','NW'], [1,2,4,8,16,32,64,128]))
assert set(meta['pairs']) == set(PAIRS) == set(BACKGROUND) == set(FOREGROUND)

def edges(im):
 return (tuple(im.getpixel((x,0)) for x in range(16)),
         tuple(im.getpixel((15,y)) for y in range(16)),
         tuple(im.getpixel((x,15)) for x in range(16)),
         tuple(im.getpixel((0,y)) for y in range(16))) # N,E,S,W

def ground(name):
 strip=Image.open(OUT/(name+'_ground.png')).convert('RGBA')
 assert strip.size==(64,16)
 assert {color for _,color in strip.getcolors(257)} <= set(RGB), name
 return [edges(strip.crop((v*16,0,v*16+16,16))) for v in range(4)]

total=0
for pair_index,(name,(fg,bg,fa,ba)) in enumerate(PAIRS.items()):
 atlas=Image.open(OUT/(name+'.png')).convert('RGBA')
 assert atlas.size==(128,384)
 colors = atlas.getcolors(257)
 assert colors is not None and {color for _,color in colors} <= (set(RGB) | {(0,0,0,0)}), name
 assert dict((color,count) for count,color in colors).get((0,0,0,0),0) == 4*16*16, name
 for v in range(4):
  assert atlas.crop((112,(v*6+5)*16,128,(v*6+6)*16)).getbbox() is None
 tiles={}
 for mask in MASKS:
  cx,cy=meta['mask_to_atlas'][str(mask)]
  tiles[mask]=[]
  for v in range(4):
   tile=atlas.crop((cx*16,(cy+6*v)*16,cx*16+16,(cy+6*v)*16+16))
   expected=draw(mask,fg,bg,fa,ba,pair_index*4+v+1,name=='lava_cave')
   assert tile.tobytes()==expected.tobytes(), (name,mask,v,'stale or modified atlas')
   tiles[mask].append(edges(tile))
 bg_edges=ground(BACKGROUND[name]);fg_edges=ground(FOREGROUND[name])
 # Any filled foreground variant is interchangeable with a foreground strip;
 # any ground variant is interchangeable with the surrounding material.
 assert all(all(c==RGB[fg] for side in e for c in side) for e in fg_edges),(name,'foreground strip')
 assert all(all(c==RGB[bg] for side in e for c in side) for e in bg_edges),(name,'background strip')
 for variant in range(4):
  assert tiles[255][variant]==fg_edges[variant], (name,'filled foreground tile')
 for pairs,edge_a,edge_b in [(horizontal,1,3),(vertical,2,0)]:
  for ma,mb in pairs:
   aa=tiles[ma] if ma is not None else bg_edges
   bb=tiles[mb] if mb is not None else bg_edges
   for ea in aa:
    for eb in bb:
     assert ea[edge_a]==eb[edge_b],(name,ma,mb,edge_a,edge_b)
     total+=1
print(f'PASS: {len(PAIRS)} terrain atlases, {len(horizontal)} horizontal and {len(vertical)} vertical valid mask pairs, {total} actual variant-to-variant joins; all interior atlas pixels match the builder, all ground strip edges, 256 normalizations, rotations, reflections and concave corners.')
