#!/usr/bin/env python3
"""Check center, radius, palette and animation of the authored area cues."""
from math import hypot, sqrt
from pathlib import Path
from PIL import Image
import build_area_feedback as builder

out = builder.OUT
palette = {builder.color(i) for i in range(16)}

def pixels(im):
    return {(x,y): p for y in range(im.height) for x in range(im.width)
            if (p := im.getpixel((x,y)))[3]}

def check(im, r, allowed):
    assert im.size == (2*r+1, 2*r+1)
    data = im.get_flattened_data() if hasattr(im, 'get_flattened_data') else im.getdata()
    assert all(p[3] in (0,255) and (p[3] == 0 or p in palette) for p in data)
    points = pixels(im)
    assert points
    for x,y in points:
        d = hypot(x-r,y-r)
        assert any(lo <= d <= hi for lo,hi in allowed), (x,y,d,allowed)
    for x,y in ((r,0),(r,2*r),(0,r),(2*r,r)):
        assert (x,y) in points, (r,x,y)
    return points

eps=sqrt(.5)
wind=Image.open(out/'thunderbolt_windup.png').convert('RGBA')
assert wind.size == (804,201)
outer=[]; inner=[]
for i in range(4):
    frame=wind.crop((201*i,0,201*(i+1),201))
    points=check(frame,100,[(99-eps,100+eps),(93-eps,94+eps)])
    outer.append({xy:p for xy,p in points.items() if hypot(xy[0]-100,xy[1]-100)>97})
    inner.append(sum(hypot(x-100,y-100)<97 for x,y in points))
assert all(part==outer[0] for part in outer)
assert inner[0] == 0 and all(a<b for a,b in zip(inner,inner[1:])),inner
for name,r in [('dark_hole_pull.png',117),('dark_hole_core_range.png',25)]:
    check(Image.open(out/name).convert('RGBA'),r,[(r-1-eps,r+eps)])
# Byte-for-byte independent reconstruction confirms checked-in authored images.
for i in range(4):
    assert wind.crop((201*i,0,201*(i+1),201)).tobytes() == builder.thunder(i).tobytes()
for name,r,n,a,b in [('dark_hole_pull.png',117,32,10,14),('dark_hole_core_range.png',25,12,2,13)]:
    assert Image.open(out/name).convert('RGBA').tobytes() == builder.ring_image(r,n,a,b).tobytes()
print('PASS: palette, binary alpha, centered radii, fixed perimeter, countdown and reproducible pixels')
