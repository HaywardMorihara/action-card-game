#!/usr/bin/env python3
"""Build pixel-raster, world-unit area cues for the existing prototype effects."""
from pathlib import Path
from math import cos, sin, tau
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/area_feedback'
PALETTE=['#e4a672','#b86f50','#743f39','#3f2832','#9e2835','#e53b44','#fb922b','#ffe762','#63c64d','#327345','#193d3f','#4f6781','#afbfd2','#ffffff','#2ce8f4','#0484d1']

def color(index): return tuple(bytes.fromhex(PALETTE[index][1:]))+(255,)
def canvas(radius): return Image.new('RGBA',(2*radius+1,2*radius+1),(0,0,0,0))

def dashed_ring(im, radius, segments, duty, outside, inside, progress=1.0):
    """Integer-center radial samples; perimeter radius remains fixed per frame."""
    cx=(im.width-1)//2;cy=(im.height-1)//2
    # Oversampling fills the stepped raster without antialiasing. A wrapped
    # segment begins at north; all four cardinal positions are present.
    samples=8192
    pixels=im.load()
    for i in range(samples):
        phase=i/samples
        if phase >= progress: continue
        if (phase*segments)%1.0 >= duty: continue
        angle=tau*phase
        for r,ink in ((radius,outside),(radius-1,inside)):
            x=round(cx+sin(angle)*r);y=round(cy-cos(angle)*r)
            pixels[x,y]=color(ink)

def thunder(stage):
    im=canvas(100)
    dashed_ring(im,100,32,.65,3,7)
    # Countdown sectors are an inner cue, not the area boundary. The four
    # phases correspond to elapsed 0, 1/4, 1/2, 3/4 of the windup.
    if stage: dashed_ring(im,94,24,.30,6,13,stage/4)
    return im

def ring_image(radius, segments, outside,inside):
    im=canvas(radius);dashed_ring(im,radius,segments,.65,outside,inside);return im

def build():
    OUT.mkdir(parents=True,exist_ok=True)
    wind=Image.new('RGBA',(201*4,201),(0,0,0,0))
    for i in range(4):wind.paste(thunder(i),(i*201,0))
    wind.save(OUT/'thunderbolt_windup.png')
    ring_image(117,32,10,14).save(OUT/'dark_hole_pull.png')
    ring_image(25,12,2,13).save(OUT/'dark_hole_core_range.png')
    print('Built centered area feedback textures in',OUT)

if __name__=='__main__':build()
