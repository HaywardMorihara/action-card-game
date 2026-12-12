#!/usr/bin/env python3
"""Draw an independent centered snow particle at the current game's texture size."""
from pathlib import Path
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]
OUTPUT=ROOT/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/ambient/snow_particle_16.png'

def build():
    # A tiny centered fleck, authored from Endesga 16 color values. It does not
    # read, crop or copy the later game-only snowflake image.
    im=Image.new('RGBA',(16,16),(0,0,0,0))
    for (x,y),color in [((7,7),'ffffff'),((8,7),'afbfd2'),((7,8),'afbfd2'),((8,8),'4f6781')]:
        im.putpixel((x,y),tuple(bytes.fromhex(color))+(255,))
    OUTPUT.parent.mkdir(parents=True,exist_ok=True)
    im.save(OUTPUT)
    print('Built',OUTPUT)

if __name__=='__main__': build()
