#!/usr/bin/env python3
"""Build display-only pixel lightning and its two game-scale pulse sheets."""
from pathlib import Path
from math import cos, sin, tau
from PIL import Image, ImageDraw

DEST = Path(__file__).resolve().parents[1] / 'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/strike'
DARK = (25, 61, 63, 255)
BLUE = (4, 132, 209, 255)
CYAN = (44, 232, 244, 255)
WHITE = (255, 255, 255, 255)


def build_bolt():
    out = Image.new('RGBA', (65 * 3, 105))
    for frame in range(3):
        im = Image.new('RGBA', (65, 105))
        d = ImageDraw.Draw(im)
        if frame < 2:
            # Hand-shaped zigzag and a short, disconnected offshoot; no contour.
            d.polygon([(45,6),(52,6),(40,25),(48,28),(33,51),(42,54),(32,88),
                       (25,81),(30,60),(18,57),(35,32),(28,29)], fill=CYAN)
            d.polygon([(45,6),(49,6),(36,29),(43,30),(27,55),(36,57),(30,80),
                       (33,61),(23,57),(40,31),(33,29)], fill=WHITE if frame == 0 else BLUE)
            d.line([(29,29),(21,37),(24,42),(12,52)], fill=BLUE, width=2)
            d.line([(30,30),(23,37),(25,42),(13,52)], fill=CYAN, width=1)
        else:
            # Residual separated fragments, not a thin traced outline.
            for x,y in [(45,9),(34,30),(40,33),(25,56),(34,59),(31,83)]:
                d.rectangle((x,y,x+2,y+2), fill=CYAN if (x+y)%2 else BLUE)
        for x,y in [(13,84),(46,76),(50,94),(23,101)]:
            if frame < 2 or (x+y)%2:
                d.rectangle((x,y,x+1,y+1), fill=WHITE if frame == 0 else CYAN)
        out.alpha_composite(im,(65*frame,0))
    return out


def build_pulse(radius):
    size = 2 * radius + 1
    out = Image.new('RGBA', (size * 6, size))
    for frame in range(6):
        im = Image.new('RGBA', (size,size))
        d = ImageDraw.Draw(im)
        # Sample the live script's radius easing at the middle of each display frame.
        t = (frame + .5) / 6
        eased = 1 - (1 - t) ** (1 / .65)
        r = 4 + (radius - 4) * eased
        # Four color-separated, broken arcs provide motion without a continuous contour.
        segments = max(48, radius * 5)
        for i in range(segments):
            if (i * 16 // segments + frame) % 4 == 0:
                continue
            angle = tau * i / segments
            x, y = round(radius + r*cos(angle)), round(radius + r*sin(angle))
            color = (WHITE, CYAN, BLUE)[(i * 8 // segments + frame) % 3]
            if frame == 5 and i % 3 != 0:
                continue
            d.point((x,y), fill=color)
        out.alpha_composite(im,(frame*size,0))
    return out


def build_impact():
    out = Image.new('RGBA', (17 * 6, 17))
    directions = [(1,0),(-1,0),(0,1),(0,-1),(1,1),(-1,1),(1,-1),(-1,-1)]
    for frame in range(5):
        im = Image.new('RGBA',(17,17))
        d = ImageDraw.Draw(im)
        for i,(dx,dy) in enumerate(directions):
            if frame >= 3 and i % 2: continue
            distance = 2 + frame
            x,y = 8 + dx*distance, 8 + dy*distance
            color = WHITE if frame < 2 and i%2==0 else CYAN
            d.rectangle((x,y,x+1,y+1),fill=color)
        if frame < 2:
            d.rectangle((7,7,9,9),fill=WHITE)
        out.alpha_composite(im,(frame*17,0))
    return out


def generate():
    return {'bolt.png':build_bolt(), 'impact.png':build_impact(), 'pulse_100.png':build_pulse(100)}

if __name__ == '__main__':
    DEST.mkdir(parents=True,exist_ok=True)
    for name, image in generate().items():
        image.save(DEST/name)
        print(f'Wrote {DEST/name}')
