#!/usr/bin/env python3
"""Build the optional Endesga 16 Dark Hole visual; this defines no gameplay."""
from math import cos, sin, pi
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / 'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/dark_hole_visual'
PALETTE = ['#e4a672','#b86f50','#743f39','#3f2832','#9e2835','#e53b44','#fb922b','#ffe762','#63c64d','#327345','#193d3f','#4f6781','#afbfd2','#ffffff','#2ce8f4','#0484d1']

def color(index):
    return tuple(bytes.fromhex(PALETTE[index][1:])) + (255,)

def build():
    core = Image.new('RGBA', (51, 51))
    d = ImageDraw.Draw(core)
    d.ellipse((0, 0, 50, 50), fill=color(3))
    d.ellipse((5, 5, 45, 45), fill=color(10))
    d.ellipse((10, 10, 40, 40), fill=color(3))
    # Internal value clusters are decorative; they are not collision markers.
    for x, y, w, h, c in [(16,10,5,2,11),(32,15,4,2,15),(11,28,4,2,11),(24,37,5,2,15),(33,30,3,2,12),(18,21,4,2,11),(28,24,3,2,14)]:
        d.rectangle((x, y, x+w-1, y+h-1), fill=color(c))
    sheet = Image.new('RGBA', (207*8, 207))
    for frame in range(8):
        im = Image.new('RGBA', (207, 207))
        d = ImageDraw.Draw(im)
        phase = frame * (pi/2) / 8
        for arm in range(4):
            previous = None
            for i in range(401):
                t = i / 400
                radius = 25 + (117 * .88 - 25) * t
                angle = arm * pi/2 + t*pi - phase
                pos = (round(103 + cos(angle)*radius), round(103 + sin(angle)*radius))
                # Short separated clusters, with mixed light/dark values.
                band, local = int(t*13), (t*13) % 1
                if local > .60 or (band % 5 == 4 and local > .38):
                    previous = None
                    continue
                ink = 11 if local < .34 else (14 if band % 2 else 12)
                if previous is not None:
                    d.line((previous, pos), fill=color(ink), width=2 if band % 3 else 1)
                previous = pos
        sheet.paste(im, (207*frame, 0))
    return sheet, core

def main():
    OUT.mkdir(parents=True, exist_ok=True)
    arms, core = build()
    arms.save(OUT / 'arms.png')
    core.save(OUT / 'core.png')
    print('Built optional Dark Hole art in', OUT)

if __name__ == '__main__':
    main()
