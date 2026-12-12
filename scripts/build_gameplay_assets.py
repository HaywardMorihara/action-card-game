#!/usr/bin/env python3
"""Draw the ACG gameplay sprite sheets at native resolution; requires Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / 'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/gameplay'
COLORS = ['#e4a672','#b86f50','#743f39','#3f2832','#9e2835','#e53b44','#fb922b','#ffe762','#63c64d','#327345','#193d3f','#4f6781','#afbfd2','#ffffff','#2ce8f4','#0484d1']

def frame():
    im = Image.new('RGBA', (16, 16), (0,0,0,0))
    return im, ImageDraw.Draw(im)

def rect(d, box, c): d.rectangle(box, fill=COLORS[c])
def poly(d, coords, c): d.polygon(coords, fill=COLORS[c])
def dots(d, points, c): d.point(points, fill=COLORS[c])

def sheet(name, frames):
    out = Image.new('RGBA', (16*len(frames), 16), (0,0,0,0))
    for i, im in enumerate(frames):
        assert im.size == (16, 16)
        out.paste(im, (i*16,0))
    OUT.mkdir(parents=True, exist_ok=True)
    out.save(OUT/(name+'.png'))

# Fixed contact point y=14 for each state. The lid lifts clear of the body.
def chest(pose):
    im,d = frame()
    if pose == 0:                 # closed, lock catches the lid
        rect(d,(3,5,12,6),0); rect(d,(2,7,13,10),1); rect(d,(3,7,12,7),6)
        rect(d,(3,11,12,13),2); rect(d,(3,9,12,11),1)
        rect(d,(2,12,13,13),0); rect(d,(7,8,8,10),7)
    elif pose == 1:               # squash before opening
        rect(d,(3,6,12,7),0); rect(d,(2,8,13,10),1); rect(d,(3,8,12,8),6)
        rect(d,(3,11,12,13),2); rect(d,(3,10,12,11),1)
        rect(d,(2,12,13,13),0); rect(d,(7,9,8,10),7)
    else:
        top = [0,0,5,4,3,3][pose]
        # Thin lid moves back and up; hinged side supports keep it attached.
        rect(d,(3,top,12,top+1),0); rect(d,(4,top+1,11,top+1),6)
        rect(d,(3,top+2,4,8),1); rect(d,(11,top+2,12,8),1)
        # Exposed hollow and front lip stay at a fixed height.
        rect(d,(5,7,10,10),2); rect(d,(4,8,11,9),3)
        rect(d,(2,10,13,13),1); rect(d,(3,10,12,10),6)
        rect(d,(3,12,12,13),0); rect(d,(7,10,8,11),7)
        if pose == 4:
            dots(d,[(2,3),(13,4),(7,1)],7)
    return im
sheet('cache_open', [chest(i) for i in range(6)])

# Three rewards use a common 16px bob and contact shadow but distinct forms.
# The stable outline-free shapes communicate a stack, medicine and a new card.
def reward(kind, n):
    im,d=frame(); y=[0,-1,-2,-1][n]
    rect(d,(5,14,10,14),11)
    if kind=='draw':
        # Three offset cards and a downward draw arrow, each readable at 1x.
        rect(d,(5,7+y,8,12+y),1); rect(d,(5,7+y,8,11+y),0)
        rect(d,(8,6+y,11,11+y),0); rect(d,(8,6+y,11,10+y),7)
        rect(d,(11,5+y,14,10+y),13); rect(d,(11,5+y,14,5+y),7)
        rect(d,(2,0,3,2),13); poly(d,[(0,2),(5,2),(3,5),(2,5)],5)
    elif kind=='heal':
        rect(d,(7,3+y,9,4+y),12); rect(d,(6,5+y,10,5+y),13)
        rect(d,(5,6+y,11,11+y),5); rect(d,(6,7+y,10,11+y),4)
        rect(d,(8,7+y,8,10+y),13); rect(d,(6,8+y,10,8+y),13)
        rect(d,(6,12+y,10,12+y),1)
    elif kind=='new_card':
        rect(d,(4,4+y,10,11+y),15); rect(d,(4,3+y,10,9+y),14)
        rect(d,(5,4+y,9,9+y),13); rect(d,(6,5+y,8,8+y),15)
        rect(d,(7,6+y,7,7+y),7)
        # Acquisition plus at upper right, independent of the card's color.
        rect(d,(12,2+y,12,5+y),7); rect(d,(11,3+y,13,3+y),7)
    return im
for k in ('draw','heal','new_card'):
    sheet('reward_'+k, [reward(k,n) for n in range(4)])

# Garden: seed mound, dry sprout, watered sprout and flowering state.
def garden(pose):
    im,d=frame()
    poly(d,[(2,11),(4,9),(11,9),(13,11),(12,13),(3,13)],1)
    rect(d,(4,12,11,13),2); dots(d,[(4,10),(11,11)],0)
    if pose == 0:
        dots(d,[(7,9),(8,9)],7)
    else:
        rect(d,(7,7,8,10),9)
        poly(d,[(7,9),(4,8),(3,6),(5,6),(7,7)],8)
        poly(d,[(8,8),(11,5),(12,5),(11,7),(9,9)],9)
        if pose >= 2:
            rect(d,(6,5,8,7),8)
            # Wet soil and surrounding droplets remain visible as a state.
            rect(d,(4,11,6,11),15); rect(d,(9,11,11,11),15)
            rect(d,(2,14,5,14),14); rect(d,(10,14,13,14),14)
        if pose == 3:
            rect(d,(6,3,8,5),13); dots(d,[(7,2),(5,4),(9,4),(7,6)],7)
    return im
sheet('garden_states',[garden(n) for n in range(4)])

# Sealed cache stone, unlock flash and an open hollow. Base stays fixed.
def seal(pose):
    im,d=frame()
    poly(d,[(3,5),(5,3),(10,3),(12,5),(12,13),(3,13)],11)
    rect(d,(4,5,11,12),12); rect(d,(5,6,10,11),11)
    rect(d,(3,13,12,14),10)
    if pose == 0:
        rect(d,(7,6,8,11),14); rect(d,(5,8,10,9),14)
    elif pose == 1:
        rect(d,(6,6,9,10),7); rect(d,(4,8,11,9),13)
        dots(d,[(3,4),(12,4),(7,1),(13,8)],7)
    else:
        rect(d,(5,7,10,11),10); rect(d,(6,7,9,7),15)
        dots(d,[(7,9),(9,10)],14)
    return im
sheet('seal_states',[seal(i) for i in range(3)])

# Four frame attacks and feedback; everything is transparent and additive in use.
def water(n):
    im,d=frame()
    if n < 3:
        y=[0,2,4][n]; poly(d,[(8,2+y),(5,6+y),(5,9+y),(7,11+y),(9,11+y),(11,9+y),(11,6+y)],15)
        poly(d,[(7,5+y),(6,7+y),(6,9+y),(8,10+y),(9,9+y),(9,6+y)],14)
        rect(d,(7,6+y,7,8+y),13)
    elif n == 3:
        rect(d,(4,11,12,12),14); rect(d,(6,9,10,11),12); dots(d,[(3,8),(12,7),(8,6)],14)
    elif n == 4:
        rect(d,(2,12,5,12),14); rect(d,(10,12,13,12),14); rect(d,(6,10,9,10),12); dots(d,[(3,9),(12,9)],12)
    else:
        rect(d,(4,13,6,13),12); rect(d,(10,13,12,13),12)
    return im
sheet('water_cast',[water(i) for i in range(6)])

def lightning(n):
    im,d=frame()
    if n in (0,1,2):
        x=[1,0,-1][n]
        poly(d,[(8+x,1),(5+x,6),(7+x,6),(4+x,13),(11+x,6),(9+x,6),(12+x,1)],7)
        poly(d,[(8+x,2),(6+x,6),(8+x,6),(6+x,10),(10+x,6),(8+x,6),(10+x,2)],13)
        if n == 1: dots(d,[(3,5),(12,9),(11,12)],14)
    elif n==3:
        rect(d,(6,5,9,10),7); rect(d,(7,4,8,11),13); rect(d,(4,7,11,8),13)
    else:
        dots(d,[(4,3),(11,4),(2,9),(12,11),(7,13)],7 if n==4 else 12)
    return im
sheet('lightning_strike',[lightning(i) for i in range(5)])

def hit(n):
    im,d=frame()
    if n == 0:
        rect(d,(7,6,8,9),13); rect(d,(6,7,9,8),13)
    elif n == 1:
        poly(d,[(8,1),(9,6),(14,5),(10,8),(14,11),(9,10),(8,15),(6,10),(2,12),(5,8),(1,6),(6,6)],6)
        rect(d,(6,6,9,9),7); rect(d,(7,7,8,8),13)
    elif n == 2:
        rect(d,(7,2,8,4),7); rect(d,(7,11,8,13),6); rect(d,(2,7,4,8),6); rect(d,(11,7,13,8),7)
        dots(d,[(4,4),(11,4),(4,11),(11,11)],13)
    else: dots(d,[(4,3),(12,5),(3,11),(11,12)],0)
    return im
sheet('hit_impact',[hit(i) for i in range(4)])

def heal(n):
    im,d=frame()
    # Broad, non-contiguous highlight marks keep the underlying actor visible.
    colors=[8,13,8,7]
    for x,y in [(4,10),(10,6),(6,3)]:
        y=(y-n*2)%12+1
        rect(d,(x,y,x+1,y+2),colors[n]); rect(d,(x-1,y+1,x+2,y+1),colors[n])
    return im
sheet('heal_glimmer',[heal(i) for i in range(4)])

def telegraph(n):
    im,d=frame()
    # Dashes deliberately leave the ground visible beneath the warning.
    c=[4,5,4,5][n]
    rect(d,(6,3,9,3),c); rect(d,(6,12,9,12),c)
    rect(d,(3,6,3,9),c); rect(d,(12,6,12,9),c)
    dots(d,[(4,4),(11,4),(4,11),(11,11)],13)
    if n%2: dots(d,[(7,6),(8,6),(7,9),(8,9)],13)
    return im
sheet('attack_telegraph',[telegraph(i) for i in range(4)])
print('Built gameplay assets in', OUT)
