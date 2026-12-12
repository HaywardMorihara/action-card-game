#!/usr/bin/env python3
"""Draw reusable, pixel-aligned feedback for the existing card effects.

Run from any directory; requires Pillow. Frames are hand authored from integer
coordinates and Endesga 16 palette entries, with no smoothing or partial alpha.
"""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / 'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/card_effects'
COLORS = ['#e4a672','#b86f50','#743f39','#3f2832','#9e2835','#e53b44','#fb922b','#ffe762','#63c64d','#327345','#193d3f','#4f6781','#afbfd2','#ffffff','#2ce8f4','#0484d1']

def frame(size):
    image = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    return image, ImageDraw.Draw(image)

def sheet(name, frames):
    size = frames[0].width
    output = Image.new('RGBA', (size * len(frames), size), (0, 0, 0, 0))
    for n, im in enumerate(frames):
        assert im.size == (size, size)
        output.paste(im, (size*n, 0))
    OUT.mkdir(parents=True, exist_ok=True)
    output.save(OUT / (name + '.png'))

def pixel_card(draw, x, y, color=0):
    # Three material planes and a highlight, no dark perimeter.
    draw.rectangle((x,y,x+4,y+6), fill=COLORS[color])
    draw.rectangle((x+1,y+1,x+3,y+4), fill=COLORS[13])
    draw.point((x+2,y+2), fill=COLORS[15])

def draw_cards(n):
    im, d = frame(16)
    # A right-pointing route and a card travelling along it indicate arrival.
    x=[1,3,6,8,10][n]
    pixel_card(d, x, 2, 0)
    d.line((2,12,13,12),fill=COLORS[7])
    d.point([(11,10),(12,11),(12,13),(11,14)],fill=COLORS[7])
    return im

def recover_cards(n):
    im, d = frame(16)
    # The arrow bends back toward the left: distinct destination from draw.
    x=[10,8,6,3,1][n]
    pixel_card(d, x, 2, 12)
    d.line((2,12,12,12),fill=COLORS[14])
    d.line((12,10,14,10),fill=COLORS[14])
    d.line((14,10,14,11),fill=COLORS[14])
    d.point([(3,10),(2,11),(2,13),(3,14)],fill=COLORS[14])
    return im

def banish(n):
    im, d = frame(16)
    if n < 2:
        pixel_card(d, 5, 4, 12)
        if n == 1:
            d.line((4,12,11,3),fill=COLORS[6],width=1)
    elif n == 2:
        d.rectangle((6,5,9,10),fill=COLORS[12])
        d.line((4,12,11,3),fill=COLORS[6],width=1)
        d.point([(3,5),(12,10)],fill=COLORS[7])
    elif n == 3:
        d.rectangle((7,6,8,8),fill=COLORS[7]); d.point([(4,4),(11,5),(3,11),(12,11)],fill=COLORS[6])
    else:
        d.point([(2,3),(13,4),(4,12),(12,13)],fill=COLORS[7])
    return im

def mix(n):
    im,d = frame(16)
    # A leafy root and stoppered bottle converge before the result flash.
    if n < 3:
        root_x=[1,3,5][n]; bottle_x=[11,9,7][n]
        d.rectangle((root_x+1,7,root_x+2,11),fill=COLORS[0])
        d.point([(root_x,6),(root_x+2,5),(root_x+3,6)],fill=COLORS[8])
        d.point([(root_x,12),(root_x+3,12)],fill=COLORS[1])
        d.rectangle((bottle_x,7,bottle_x+3,11),fill=COLORS[5])
        d.rectangle((bottle_x+1,5,bottle_x+2,6),fill=COLORS[0])
        d.point((bottle_x+1,8),fill=COLORS[13])
    if n in (2,3):
        d.line((7,2,7,13),fill=COLORS[7]);d.line((2,7,13,7),fill=COLORS[7]);d.rectangle((6,6,8,8),fill=COLORS[13])
    if n == 4:
        d.point([(3,4),(12,3),(4,12),(12,11)],fill=COLORS[7]);d.rectangle((7,6,8,8),fill=COLORS[13])
    return im

def speed(n):
    im,d = frame(16)
    # Underfoot dust: place at the feet, not on the character's face.
    x=[0,2,4,6][n]
    d.line((x,10,min(x+3,15),10),fill=COLORS[12])
    d.line((max(0,x-2),13,min(x+1,15),13),fill=COLORS[13])
    d.point((min(15,x+5),12),fill=COLORS[7])
    if n%2 == 0: d.point((max(0,x-1),8),fill=COLORS[7])
    return im

def vortex(n):
    im,d = frame(32)
    # Two stepped arms spiral inward; each phase turns the silhouette itself.
    d.ellipse((10,10,21,21), fill=COLORS[10])
    d.ellipse((12,12,19,19), fill=COLORS[3])
    d.line([(15,1),(21,2),(25,5),(27,9),(27,13),(24,16),(21,17),(19,16)], fill=COLORS[15], width=2)
    d.line([(16,30),(10,29),(6,26),(4,22),(4,18),(7,15),(10,14),(12,15)], fill=COLORS[11], width=2)
    d.line([(18,3),(22,4),(25,7),(26,10)],fill=COLORS[14])
    d.line([(13,28),(9,27),(6,24),(5,21)],fill=COLORS[12])
    d.point([(16,5),(24,13),(15,26),(7,18)],fill=COLORS[13])
    rotations=[None,Image.Transpose.ROTATE_90,Image.Transpose.ROTATE_180,Image.Transpose.ROTATE_270]
    return im if n == 0 else im.transpose(rotations[n])

def reject(n):
    im,d=frame(16)
    # Broken red bars are visually different from a successful glint.
    if n < 3:
        d.rectangle((7,2,8,8),fill=COLORS[5])
        d.rectangle((7,11,8,12),fill=COLORS[6])
        if n == 1: d.point([(4,5),(11,5)],fill=COLORS[7])
    else:
        d.point([(7,4),(8,5),(7,10),(8,11)],fill=COLORS[6])
    return im

sheet('card_draw', [draw_cards(n) for n in range(5)])
sheet('card_recover', [recover_cards(n) for n in range(5)])
sheet('card_banish', [banish(n) for n in range(5)])
sheet('ingredient_mix', [mix(n) for n in range(5)])
sheet('speed_dust', [speed(n) for n in range(4)])
sheet('dark_hole_core', [vortex(n) for n in range(4)])
sheet('action_rejected', [reject(n) for n in range(4)])
print('Built card feedback sheets in', OUT)
