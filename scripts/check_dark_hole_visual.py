#!/usr/bin/env python3
"""Check reproducibility, palette, alpha, texture geometry and content."""
from math import hypot
from PIL import Image
import build_dark_hole_visual as builder

palette = {builder.color(i) for i in range(16)}
arms = Image.open(builder.OUT / 'arms.png').convert('RGBA')
core = Image.open(builder.OUT / 'core.png').convert('RGBA')
assert arms.size == (1656, 207) and core.size == (51, 51)
for actual, expected in zip((arms, core), builder.build()):
    assert actual.tobytes() == expected.tobytes()
    data = actual.get_flattened_data() if hasattr(actual, 'get_flattened_data') else actual.getdata()
    for pixel in data:
        assert pixel[3] in (0, 255) and (pixel[3] == 0 or pixel in palette)
for index in range(8):
    f = arms.crop((207*index, 0, 207*(index+1), 207))
    points = [(x,y) for y in range(207) for x in range(207) if f.getpixel((x,y))[3]]
    assert len(points) > 500
    assert max(hypot(x-103,y-103) for x,y in points) < 105
    assert min(hypot(x-103,y-103) for x,y in points) >= 23
    assert all(any((x-103)*sx > 5 and (y-103)*sy > 5 for x,y in points) for sx in (-1,1) for sy in (-1,1))
assert len({arms.crop((207*i,0,207*(i+1),207)).tobytes() for i in range(8)}) == 8
print('PASS: reproducible pixels, palette, alpha, eight distinct bounded arm frames and centered 51px core')
