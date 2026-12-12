#!/usr/bin/env python3
"""Reconstruct the current 8x8 leaf particle strip from supplied CC0 art."""
from pathlib import Path
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]
PACK=ROOT/'assets/art/asset_packs/rpg_asset_pack_v2.0'
SOURCE=PACK/'decoratives/autumn/leaves.png'
OUTPUT=PACK/'game_layouts/autumn_leaves_particle.png'

def build():
    src=Image.open(SOURCE).convert('RGBA')
    if src.size!=(8,4):
        raise ValueError(f'Expected original 8x4 leaf strip, got {src.size}')
    # Keep the supplied opaque leaf pixels unmodified. Discard its translucent
    # gray shadow and pad to the game's 8x8 texture dimensions.
    out=Image.new('RGBA',(8,8),(0,0,0,0))
    for y in range(src.height):
        for x in range(src.width):
            pixel=src.getpixel((x,y))
            if pixel[3]==255:
                out.putpixel((x,y),pixel)
    OUTPUT.parent.mkdir(parents=True,exist_ok=True)
    out.save(OUTPUT)
    print('Built',OUTPUT)

if __name__=='__main__': build()
