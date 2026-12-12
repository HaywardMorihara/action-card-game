#!/usr/bin/env python3
"""Build the hand-authored 16px expansion sheets (requires Pillow)."""
from pathlib import Path
from PIL import Image, ImageDraw
import random

OUT = Path(__file__).resolve().parents[1] / 'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion'
P = ['#e4a672', '#b86f50', '#743f39', '#3f2832', '#9e2835', '#e53b44', '#fb922b', '#ffe762', '#63c64d', '#327345', '#193d3f', '#4f6781', '#afbfd2', '#ffffff', '#2ce8f4', '#0484d1']

def canvas(size=(16, 16)):
    return Image.new('RGBA', size, (0, 0, 0, 0))

def sheet(name, frames):
    OUT.mkdir(parents=True, exist_ok=True)
    im = canvas((16 * len(frames), 16))
    for i, frame in enumerate(frames):
        assert frame.size == (16, 16)
        im.paste(frame, (16 * i, 0))
    im.save(OUT / (name + '.png'))

def tile(base, marks, seed):
    im = Image.new('RGBA', (16, 16), P[base]); d = ImageDraw.Draw(im)
    rng = random.Random(seed)
    # All variants retain an untouched one-pixel border, so any two of the
    # same material repeat without a hard seam.
    for color, count, length in marks:
        for _ in range(count):
            x, y = rng.randint(2, 12), rng.randint(2, 13)
            d.line((x, y, min(13, x + rng.randint(0, length)), y), fill=P[color])
    return im

# Four variations each; tile edges are deliberately identical within a material.
for name, base, marks in [
    ('grass', 8, [(9, 10, 1), (7, 3, 0)]),
    ('earth', 0, [(1, 10, 2), (6, 4, 1)]),
    ('stone', 11, [(12, 8, 2), (10, 6, 1)]),
    ('sand', 7, [(0, 9, 2), (13, 3, 1)]),
    ('water', 15, [(14, 7, 3), (11, 4, 2)]),
    ('wood', 1, [(0, 8, 3), (2, 5, 2)]),
    ('cave', 10, [(9, 7, 2), (11, 5, 1)]),
]:
    sheet('ground_' + name, [tile(base, marks, n + 110) for n in range(4)])

# Each sprite is hand drawn on a transparent 16 x 16 canvas. Digits/letters
# identify Endesga palette indices; '.' leaves the pixel transparent.
K = '0123456789ABCDEF'
def sprite(rows):
    assert len(rows) <= 16 and all(len(row) <= 16 for row in rows)
    im = canvas(); pixels = im.load()
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c != '.': pixels[x, y] = tuple(bytes.fromhex(P[K.index(c)][1:])) + (255,)
    return im

props = {
'rock': ['................','................','................','................','.....CCC........','...CCBBCC.......','..CBBBBBBC......','..BBBBBBBBB.....','.CBBBBBBBBBC....','.BBBBBBBBBBB....','.BBABBBBBBBC....','..BAAAAAABC.....','...AAAAAA.......','................','................','................'],
'shrub': ['................','................','................','......88........','...8888888......','..888888888.....','.88898888898....','.88999888998....','.99999999999....','..999999999.....','...9999999......','................','................','................','................','................'],
'flowers': ['................','................','...7.......5....','..777.....555...','...7.......5....','...9.......9....','...9..7....9....','..99.777..99....','...9..7....9....','...9..9....9....','..999999..999...','................','................','................','................','................'],
'mushrooms': ['................','................','................','.....555........','...5555555......','...5575555......','....55555.......','.....00.........','.....00..666....','.....00.66766...','....000..666....','.........00.....','........000.....','................','................','................'],
'stump': ['................','................','................','................','...00000000.....','..0111111110....','..1011111101....','..1100000111....','..1111111111....','...22222222.....','...21111112.....','...21111112.....','..2222222222....','................','................','................'],
'barrel': ['................','................','................','....111111......','...10000001.....','...22222222.....','...21111112.....','...21101112.....','...21101112.....','...21111112.....','...22222222.....','....111111......','................','................','................','................'],
'crate': ['................','................','................','...111111111....','...100000001....','...101111101....','...101011101....','...101101101....','...101110101....','...101111101....','...100000001....','...111111111....','................','................','................','................'],
'lantern': ['................','.......1........','......111.......','......1.1.......','.....11111......','.....17771......','.....17771......','.....17771......','.....11111......','......111.......','................','................','................','................','................','................'],
'well': ['................','....22222222....','...1111111111...','..111111111111..','....1......1....','....1.0000.1....','....1.0FF0.1....','..CCCCCCCCCCCC..','..CBBBBBBBBBBC..','..CBBCCCCBBBBC..','..CBBBBBBBBBBC..','...CCCCCCCCCC...','................','................','................','................'],
'planter': ['................','......8.........','...8.888..8.....','..888.9..888....','...9..9...9.....','...9..9...9.....','..1111111111....','...10000001.....','...11111111.....','....111111......','................','................','................','................','................','................'],
'ruin_pillar': ['................','....CCCCCCCC....','....CBBBBBBC....','.....BBBBBB.....','.....BBCBBB.....','.....BBBBBB.....','.....BBBBBB.....','.....BBBBCB.....','.....BBBBBB.....','.....BBBBBB.....','....CBBBBBBC....','...CCCCCCCCCC...','................','................','................','................'],
'ruin_rubble': ['................','................','................','................','................','................','...CCC..........','..CBBBC...CC....','..CBBBBCCCBBC...','.CCBBBBBBBBBC...','.CBBBBBBBBBBBC..','..CCCCCCCCCCC...','................','................','................','................'],
'gravestone': ['................','................','.....CCCCCC.....','....CBBBBBBC....','...CBBBBBBBBC...','...CBBCCBBBBC...','...CBBB CBBBC...','...CBBCCBBBBC...','...CBBBBBBBBC...','...CBBBBBBBBC...','..CCCCCCCCCCCC..','................','................','................','................','................'],
'book_stack': ['................','................','................','................','................','................','...555555555....','...500000005....','...555555555....','..BBBBBBBBBBB...','..BCCCCCCCCCB...','..BBBBBBBBBBB...','................','................','................','................'],
'card_pack': ['................','................','................','....66666666....','....67777776....','....67CCCC76....','....67CFFC76....','....67CFFC76....','....67CCCC76....','....67777776....','....66666666....','................','................','................','................','................'],
'key': ['................','................','................','....7777........','...77..77.......','...77..77.......','....7777........','......77........','......77........','......7777......','......77.7......','......7777......','................','................','................','................'],
}
# Fix an intentional empty gap in the inscription.
props['gravestone'] = [r.replace(' ', '.') for r in props['gravestone']]
sheet('props', [sprite(rows) for rows in props.values()])

# Small, transparent effects. Each sheet is one row of equally sized frames.
def splash(n):
    im=canvas(); d=ImageDraw.Draw(im)
    if n == 0:
        d.rectangle((7,3,8,9),fill=P[14]); d.rectangle((6,7,9,10),fill=P[12])
    elif n == 1:
        d.rectangle((3,10,12,11),fill=P[14]); d.rectangle((5,8,10,10),fill=P[12]); d.point([(3,7),(12,6),(7,5)],fill=P[14])
    elif n == 2:
        d.line((2,11,5,11),fill=P[14]); d.line((10,11,13,11),fill=P[14]); d.line((6,9,9,9),fill=P[12]); d.point([(3,7),(12,7)],fill=P[12])
    else:
        d.line((3,12,6,12),fill=P[12]); d.line((10,12,12,12),fill=P[12])
    return im

def spark(n):
    im=canvas(); d=ImageDraw.Draw(im)
    if n == 0:
        d.rectangle((7,6,8,9),fill=P[7]); d.rectangle((6,7,9,8),fill=P[13])
    elif n == 1:
        d.polygon([(7,1),(9,6),(14,7),(9,9),(8,14),(6,9),(1,8),(6,6)],fill=P[7]); d.rectangle((7,7,8,8),fill=P[13])
    elif n == 2:
        d.line((7,2,7,5),fill=P[7]); d.line((7,10,7,13),fill=P[7]); d.line((2,7,5,7),fill=P[6]); d.line((10,7,13,7),fill=P[6]); d.rectangle((7,7,8,8),fill=P[13])
    else:
        d.point([(3,3),(12,4),(4,12),(12,12)], fill=P[7])
    return im

def pollen(n):
    im=canvas(); d=ImageDraw.Draw(im)
    for x,y in [(3,4),(8,3),(12,6),(5,9),(11,12),(2,13)]:
        x=(x+n)%14+1; y=(y+n*2)%14+1
        d.point((x,y),fill=P[7]);
        if (x+y+n)%2: d.point((min(15,x+1),y),fill=P[0])
    return im
sheet('effect_splash', [splash(i) for i in range(4)])
sheet('effect_spark', [spark(i) for i in range(4)])
sheet('effect_pollen', [pollen(i) for i in range(4)])

# A four-pose seedling enemy. The attack sequence has a compressed anticipation,
# a raised head, then a wide release; the last pose recovers to idle.
def seedling(pose):
    im=canvas(); d=ImageDraw.Draw(im)
    dy=[0,2,-1,0][pose]
    d.ellipse((3,10,12,14),fill=P[2]); d.rectangle((5,12,10,14),fill=P[1])
    d.line((8,10,8,6+dy),fill=P[9],width=2)
    d.polygon([(8,7+dy),(3,5+dy),(2,3+dy),(6,4+dy),(8,6+dy)],fill=P[8])
    d.polygon([(8,7+dy),(12,4+dy),(14,4+dy),(12,7+dy),(9,8+dy)],fill=P[9])
    d.ellipse((5,4+dy,11,10+dy),fill=P[8]); d.rectangle((6,8+dy,10,10+dy),fill=P[9])
    d.point([(7,7+dy),(10,7+dy)],fill=P[10])
    if pose == 2: d.point([(3,2),(13,2),(8,1)],fill=P[7])
    return im
sheet('enemy_seedling', [seedling(i) for i in range(4)])

# Terrain transitions. Mask bits indicate a neighboring cell of the *outer*
# material: N=1, E=2, S=4, W=8. These are simple 4-way edges, not a
# complete 8-neighbor autotile set (there are no isolated inner corners).
def edge_tile(inner, outer, mask):
    im=Image.new('RGBA',(16,16),P[inner]); d=ImageDraw.Draw(im)
    if mask & 1: d.rectangle((0,0,15,3),fill=P[outer])
    if mask & 2: d.rectangle((12,0,15,15),fill=P[outer])
    if mask & 4: d.rectangle((0,12,15,15),fill=P[outer])
    if mask & 8: d.rectangle((0,0,3,15),fill=P[outer])
    return im
sheet('edge_grass_earth', [edge_tile(8,0,m) for m in range(16)])
sheet('edge_water_stone', [edge_tile(15,11,m) for m in range(16)])

# 32 x 48 card faces: portrait window stays transparent so art can be layered
# beneath it. Color bands are materials, rather than a dark contour.
def card_frame(accent, light):
    im=canvas((32,48)); d=ImageDraw.Draw(im)
    d.rectangle((0,0,31,47),fill=P[accent])
    d.rectangle((2,2,29,45),fill=P[light])
    d.rectangle((4,4,27,43),fill=P[accent])
    d.rectangle((5,6,26,29),fill=(0,0,0,0))
    d.rectangle((5,32,26,33),fill=P[light])
    d.rectangle((8,38,23,39),fill=P[light])
    d.rectangle((14,35,17,42),fill=P[light])
    return im
cards=canvas((128,48))
for i, colors in enumerate([(2,0),(4,6),(15,14),(9,8)]):
    cards.paste(card_frame(*colors),(i*32,0))
cards.save(OUT/'card_frames.png')

# A 3x3 set of 16px pieces for a stretchable wooden panel, shown as a
# 48x48 reference arrangement. The center and edge segments tile.
panel=Image.new('RGBA',(48,48),P[1]); d=ImageDraw.Draw(panel)
d.rectangle((0,0,47,3),fill=P[0]); d.rectangle((0,4,3,43),fill=P[0])
d.rectangle((44,4,47,43),fill=P[2]); d.rectangle((0,44,47,47),fill=P[2])
d.rectangle((4,4,43,5),fill=P[6]); d.rectangle((4,42,43,43),fill=P[2])
panel.save(OUT/'panel_wood_9slice.png')

print('Built expansion in', OUT)
