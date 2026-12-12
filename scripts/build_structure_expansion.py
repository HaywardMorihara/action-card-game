#!/usr/bin/env python3
"""Draw modular 16px-grid environment structures (Pillow required)."""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/structures'
PAL=['#e4a672','#b86f50','#743f39','#3f2832','#9e2835','#e53b44','#fb922b','#ffe762','#63c64d','#327345','#193d3f','#4f6781','#afbfd2','#ffffff','#2ce8f4','#0484d1']

def canvas(size): return Image.new('RGBA',size,(0,0,0,0))
def rect(draw,box,c): draw.rectangle(box,fill=PAL[c])
def poly(draw,points,c): draw.polygon(points,fill=PAL[c])

def slab_tile(top, face, light, shadow, row, col, variant):
    """16px tile in a 3x3 structure. Adjacent material stays solid."""
    im=canvas((16,16)); d=ImageDraw.Draw(im)
    rect(d,(0,0,15,15),face)
    if row==0:
        rect(d,(0,0,15,3),top)
        tips=((2,7,12),(3,10),(5,8,13))[variant]
        for x in tips: rect(d,(x,4,x,4),top)
    # Large quiet color masses, with just one small faceted accent per cell.
    # Three alternatives give level builders an escape from a visible repeat.
    marks=((3,8,5,9),(9,5,11,6),(6,11,9,12))
    mark=marks[(variant + row + col) % 3]
    rect(d,mark, light if (variant+row)%2==0 else shadow)
    if row==2:
        # A few broken base stones, not a continuous dark contour.
        x=(2,6,10)[(variant+col)%3]
        rect(d,(x,13,min(13,x+3),15),shadow)
    return im

def cliff(name, top, face, light, shadow):
    for variant in range(3):
        sheet=canvas((48,48))
        for row in range(3):
            for col in range(3): sheet.paste(slab_tile(top,face,light,shadow,row,col,variant),(col*16,row*16))
        path=name if variant==0 else name.replace('.png',f'_alt{variant}.png')
        sheet.save(OUT/path)

def ruin_wall():
    for variant in range(3):
        sheet=canvas((48,48))
        for row in range(3):
            for col in range(3):
                im=canvas((16,16)); d=ImageDraw.Draw(im)
                rect(d,(0,0,15,15),11)
                if row==0:
                    rect(d,(0,0,15,4),12)
                    # Broken highlights preserve the sense of individual slabs.
                    x=(2,7,11)[(variant+col)%3]
                    rect(d,(x,2,min(x+2,13),2),13)
                marks=((3,7,7,9),(8,10,12,12),(5,5,9,7))
                rect(d,marks[(variant+row+col)%3],12 if (variant+row)%2==0 else 10)
                if row==2:
                    x=(2,6,10)[(variant+col)%3]
                    rect(d,(x,13,min(x+3,13),15),10)
                sheet.paste(im,(col*16,row*16))
        name='ruin_wall.png' if variant==0 else f'ruin_wall_alt{variant}.png'
        sheet.save(OUT/name)

def stairs():
    # Three columns by three rows: an uninterrupted 48px rise with landings at
    # both ends. The long opening gives a 16px player comfortable clearance.
    im=canvas((48,48));d=ImageDraw.Draw(im)
    rect(d,(0,0,47,47),11)
    rect(d,(0,0,47,3),12)
    for i,y in enumerate((5,11,17,23,29,35,41)):
        rect(d,(4,y,43,y+2),12)
        rect(d,(4,y+3,43,y+4),11)
        hx=(8,20,30,12,26,7,32)[i]
        rect(d,(hx,y,min(hx+4,40),y),13)
    # Broad side masses express thickness; the player moves through the center.
    rect(d,(0,4,3,43),10);rect(d,(44,4,47,43),10)
    rect(d,(0,45,47,47),11)
    rect(d,(1,43,4,44),9);rect(d,(43,44,46,45),9)
    im.save(OUT/'ruin_stairs.png')

def cave_entrance():
    im=canvas((48,48)); d=ImageDraw.Draw(im)
    # Rock mass and rim read as a silhouette against the ground; large dark
    # opening uses negative space contrast rather than an outline.
    poly(d,[(4,43),(4,17),(9,8),(16,3),(32,3),(40,8),(44,17),(44,43)],11)
    poly(d,[(8,23),(8,14),(13,8),(19,6),(19,12),(15,14),(12,21)],12)
    poly(d,[(31,5),(39,9),(43,17),(43,29),(39,25),(36,15)],12)
    poly(d,[(12,43),(12,25),(15,17),(20,13),(28,13),(33,17),(36,25),(36,43)],10)
    poly(d,[(14,43),(14,28),(18,21),(22,19),(26,19),(31,22),(34,28),(34,43)],3)
    poly(d,[(5,37),(8,33),(11,34),(12,43),(5,43)],10)
    poly(d,[(36,43),(37,34),(41,32),(44,37),(44,43)],10)
    rect(d,(5,43,43,46),11)
    rect(d,(13,43,35,47),10)
    rect(d,(7,18,9,19),13);rect(d,(35,12,38,13),13)
    rect(d,(8,29,10,30),9);rect(d,(38,25,40,26),9)
    im.save(OUT/'cave_entrance.png')

def ruin_gate():
    im=canvas((48,48));d=ImageDraw.Draw(im)
    # Pillars and lintel in three-pixel masses. Transparent central opening.
    rect(d,(4,3,43,10),11);rect(d,(6,3,41,5),12)
    rect(d,(6,11,13,42),11);rect(d,(34,11,41,42),11)
    rect(d,(4,43,15,46),10);rect(d,(32,43,43,46),10)
    rect(d,(6,13,8,19),12);rect(d,(10,24,12,28),10)
    rect(d,(35,15,38,18),12);rect(d,(38,29,40,33),10)
    rect(d,(16,7,20,9),10);rect(d,(25,4,30,5),13)
    rect(d,(5,40,8,42),9);rect(d,(37,36,40,38),9)
    im.save(OUT/'ruin_gate.png')

def columns():
    im=canvas((32,32)); d=ImageDraw.Draw(im)
    for offset in (0,16):
        rect(d,(offset+2,2,offset+13,5),12)
        rect(d,(offset+3,6,offset+12,25),11)
        rect(d,(offset+4,8,offset+5,19),12)
        rect(d,(offset+2,26,offset+13,29),10)
    # Broken right-hand column, three blocks with a jagged top.
    rect(d,(16,0,31,14),0) # erased to transparency below
    for yy in range(0,15):
        for xx in range(16,32): im.putpixel((xx,yy),(0,0,0,0))
    d=ImageDraw.Draw(im)
    poly(d,[(19,14),(20,11),(23,12),(25,9),(28,11),(28,15)],12)
    rect(d,(22,19,24,22),10);rect(d,(25,25,28,26),9)
    im.save(OUT/'ruin_columns.png')

def flooring():
    # Four individually tileable 16px stone paving variations.
    im=canvas((64,16)); d=ImageDraw.Draw(im)
    for i in range(4):
        x=i*16;rect(d,(x,0,x+15,15),11)
        if i==1: rect(d,(x+3,3,x+7,4),12);rect(d,(x+8,10,x+12,11),10)
        if i==2: rect(d,(x+4,7,x+10,8),12);rect(d,(x+9,3,x+12,4),10)
        if i==3: rect(d,(x+2,10,x+6,11),12);rect(d,(x+9,5,x+13,6),10)
    im.save(OUT/'ruin_floor.png')

def build():
    OUT.mkdir(parents=True,exist_ok=True)
    cliff('cliff_grass.png',8,11,12,10)
    cliff('cliff_cave.png',10,11,12,10)
    ruin_wall();stairs();cave_entrance();ruin_gate();columns();flooring()
    print('Built structures in',OUT)
if __name__=='__main__': build()
