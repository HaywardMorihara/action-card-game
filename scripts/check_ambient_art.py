#!/usr/bin/env python3
"""Check ambient frame sizing, tiled loops and water borders; requires Pillow."""
from pathlib import Path
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/ambient'

def frames(name, count):
    sheet=Image.open(ROOT/(name+'.png')).convert('RGBA')
    assert sheet.size == (16*count,16), (name,sheet.size)
    return [sheet.crop((i*16,0,(i+1)*16,16)) for i in range(count)]

water=frames('water_loop',4)
for frame in water:
    px=frame.load(); base=(4,132,209,255)
    assert all(px[x,y]==base for x,y in [(i,0) for i in range(16)]+[(i,15) for i in range(16)]+[(0,i) for i in range(16)]+[(15,i) for i in range(16)])
for name,dx,dy in [('snowfall',0,1),('autumn_leaves',1,1)]:
    sequence=frames(name,16)
    for i,frame in enumerate(sequence):
        a,b=frame.load(),sequence[(i+1)%16].load()
        assert all(a[x,y]==b[(x+dx)%16,(y+dy)%16] for x in range(16) for y in range(16)),(name,i)
for name in ('grass_wind','marsh_reeds','fireflies'):
    sequence=frames(name,4)
    assert len({f.tobytes() for f in sequence}) > 1,name
print('PASS: water borders and 16-frame snow/leaf wraps are continuous; grass, reed and firefly loops vary')
