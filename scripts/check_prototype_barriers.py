#!/usr/bin/env python3
"""Check the authored Grassland Ruins barrier atlas, palette and joins."""
from PIL import Image
from build_prototype_barriers import OUT, P

im=Image.open(OUT/'ruins_barriers.png').convert('RGBA')
assert im.size == (384,16)
palette={tuple(bytes.fromhex(c[1:]))+(255,) for c in P}
assert {c for _,c in im.getcolors(257)} <= palette
cells=[im.crop((i*16,0,i*16+16,16)) for i in range(24)]
def side(i,side):
 t=cells[i]
 if side=='N': return tuple(t.getpixel((x,0)) for x in range(16))
 if side=='E': return tuple(t.getpixel((15,y)) for y in range(16))
 if side=='S': return tuple(t.getpixel((x,15)) for x in range(16))
 return tuple(t.getpixel((0,y)) for y in range(16))
for i in (0,17,18,19):
 for j in (0,17,18,19):
  assert side(i,'E')==side(j,'W') and side(i,'S')==side(j,'N')
for i in (4,5,6,7):
 for j in (4,5,6,7):
  assert side(i,'E')==side(j,'W') and side(i,'S')==side(j,'N')
for group in [(8,9),(10,11)]:
 for i in group:
  for j in group:
   assert side(i,'E')==side(j,'W') and side(i,'S')==side(j,'N')
# For each outer corner, match adjacent straight banks in both directions.
for corner,edge_a,bank_a,edge_b,bank_b in [
 (13,'E',1,'S',3),(14,'W',1,'S',12),
 (15,'E',2,'N',3),(16,'W',2,'N',12)]:
 opposite={'N':'S','S':'N','E':'W','W':'E'}
 assert side(corner,edge_a)==side(bank_a,opposite[edge_a])
 assert side(corner,edge_b)==side(bank_b,opposite[edge_b])
for variants in [(1,20),(2,22)]:
 for a in variants:
  for b in variants: assert side(a,'E') == side(b,'W')
for variants in [(3,23),(12,21)]:
 for a in variants:
  for b in variants: assert side(a,'N') == side(b,'S')
for base,alt in [(1,20),(12,21),(2,22),(3,23)]:
 for edge in ('N','E','S','W'): assert side(base,edge)==side(alt,edge)
print('PASS: 24 opaque 16px cells, Endesga palette, water/wood/brush variant joins, all four shore-corner connections')
