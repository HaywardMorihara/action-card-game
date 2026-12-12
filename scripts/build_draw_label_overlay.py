#!/usr/bin/env python3
"""Generate an optional dark lettering overlay for the supplied draw pickup."""
from pathlib import Path
from PIL import Image
ROOT=Path(__file__).resolve().parents[1]
PACK=ROOT/'assets/art/asset_packs/rpg_asset_pack_v2.0'
OUT=PACK/'expansion/pickup_feedback/draw_label_dark.png'
# These four rows reproduce only the lettering, not the card or its shadow.
# The underlying supplied sprite is neither rewritten nor recolored.
GLYPH=['##..##...#..#..#', '#.#.#.#.#.#.#..#', '#.#.##..###.####', '##..#.#.#.#..##.']
original=Image.open(PACK/'pickups/draw_pickup.png').convert('RGBA')
assert original.size == (48,16)
for frame in range(3):
 for y,row in enumerate(GLYPH):
  for x,pixel in enumerate(row):
   expected=(255,231,98,255) if pixel=='#' else None
   got=original.getpixel((16*frame+x,y))
   assert (got==expected) if expected else (got[3]==0), (frame,x,y,got)
im=Image.new('RGBA',(16,16))
for y,row in enumerate(GLYPH):
 for x,pixel in enumerate(row):
  if pixel=='#':im.putpixel((x,y),(116,63,57,255))  # Endesga dark brown
OUT.parent.mkdir(parents=True,exist_ok=True)
im.save(OUT)
print('Built',OUT)
