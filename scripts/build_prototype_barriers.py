#!/usr/bin/env python3
"""Author the 16px Grassland Ruins barrier alternative (requires Pillow).

Source pixels are drawn here from the Endesga palette. No prototype image is
read or traced. Cell numbers 0–11 retain the current map's barrier categories.
"""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements'
RES='res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/'
P=['#e4a672','#b86f50','#743f39','#3f2832','#9e2835','#e53b44','#fb922b','#ffe762','#63c64d','#327345','#193d3f','#4f6781','#afbfd2','#ffffff','#2ce8f4','#0484d1']

def opaque(c): return Image.new('RGBA',(16,16),P[c])
def rect(d,box,c): d.rectangle(box,fill=P[c])
def polygon(d,points,c): d.polygon(points,fill=P[c])

def water(bank, variant=0, shore_variant=0):
    im=opaque(15);d=ImageDraw.Draw(im)
    # The original map repeats slot 0 across large pools. Keep its surface
    # quiet; three extra slots supply hand-placed ripples without a grid.
    if variant:
        x,y,n=[(4,5,4),(9,10,3),(6,8,5)][variant-1]
        rect(d,(x,y,x+n-1,y),14)
    if 'N' in bank: rect(d,(0,0,15,1),0)
    if 'S' in bank: rect(d,(0,14,15,15),0)
    if 'W' in bank: rect(d,(0,0,1,15),0)
    if 'E' in bank: rect(d,(14,0,15,15),0)
    # Tiny sand protrusions break the perfectly straight band. They stay well
    # inside each 16px cell so every neighboring edge remains unchanged.
    if shore_variant == 0:
        a,b = 4,5
        if 'N' in bank: rect(d,(a,2,b,2),0)
        if 'S' in bank: rect(d,(a,13,b,13),0)
        if 'W' in bank: rect(d,(2,a,2,b),0)
        if 'E' in bank: rect(d,(13,a,13,b),0)
    return im

def wood(variant):
    im=opaque(1);d=ImageDraw.Draw(im)
    # Broad plank faces with natural intervening joints; no dark silhouette.
    for top in (3,8,13): rect(d,(0,top,15,min(top+2,14)),0)
    marks=[[(6,4),(11,9)],[(3,4),(9,9),(12,13)],[(10,4),(4,9)],[(5,4),(12,9),(8,13)]][variant]
    for x,y in marks: rect(d,(x,y,x,y+1),2)
    if variant == 0:
        # The original slot denotes the grassy upper edge; make it a small
        # contained patch so stacking this cell does not create green stripes.
        rect(d,(2,2,5,2),9); rect(d,(4,1,4,1),8)
        rect(d,(10,6,12,6),9)
    return im

def thicket(background,variant):
    # Each obstacle cell is fully blocked in the original map, including its
    # four edges. Use connected foliage rather than isolated bushes with gaps
    # that look walkable. Outer pixels are all the same leaf color so repeated
    # variants meet without a visible cell edge.
    im=opaque(9);d=ImageDraw.Draw(im)
    if variant%2==0:
        polygon(d,[(2,6),(3,3),(6,2),(9,3),(10,5),(8,7),(5,8)],8)
        polygon(d,[(8,11),(9,9),(12,9),(14,11),(13,13),(10,14),(7,13)],10)
        rect(d,(3,11,5,12),10)
    else:
        polygon(d,[(7,6),(8,3),(11,2),(13,4),(14,6),(12,8),(9,8)],8)
        polygon(d,[(2,10),(4,9),(7,10),(8,12),(6,14),(3,13),(1,12)],10)
        rect(d,(11,11,13,12),10)
    if background == 0:
        # Small warm leaf/soil accents differentiate the two prototype slots.
        rect(d,(5,7,6,7),1)
    return im

def build():
    OUT.mkdir(parents=True,exist_ok=True)
    # 0 plain water; 1 north, 2 south, 3 west shoreline. 4 grassy-top
    # timber; 5–7 timber; 8–9 green thicket; 10–11 earth-ground thicket.
    # 12–16 add east and four outer shoreline corners; 17–19 add ripple variants.
    # 20–23 add a second small sand-clump variant of N, E, S and W banks.
    cells=[water(''),water('N'),water('S'),water('W'),wood(0),wood(1),wood(2),wood(3),
           thicket(8,0),thicket(8,1),thicket(0,0),thicket(0,1),
           water('E'),water('NW'),water('NE'),water('SW'),water('SE'),
           water('',1),water('',2),water('',3),
           water('N',shore_variant=1),water('E',shore_variant=1),
           water('S',shore_variant=1),water('W',shore_variant=1)]
    atlas=Image.new('RGBA',(16*len(cells),16),(0,0,0,0))
    for i,im in enumerate(cells): atlas.paste(im,(i*16,0))
    atlas.save(OUT/'ruins_barriers.png')
    lines=['[gd_resource type="TileSet" load_steps=3 format=3]','',
           f'[ext_resource type="Texture2D" path="{RES}ruins_barriers.png" id="1_tiles"]','',
           '[sub_resource type="TileSetAtlasSource" id="Atlas"]',
           'texture = ExtResource("1_tiles")','texture_region_size = Vector2i(16, 16)']
    for i in range(len(cells)):
        lines += [f'{i}:0/0 = 0',f'{i}:0/0/physics_layer_0/polygon_0/points = PackedVector2Array(-8, -8, 8, -8, 8, 8, -8, 8)']
    lines += ['', '[resource]','tile_size = Vector2i(16, 16)',
              'physics_layer_0/collision_layer = 4','physics_layer_0/collision_mask = 0',
              'sources/0 = SubResource("Atlas")','']
    (OUT/'ruins_barriers_tileset.tres').write_text('\n'.join(lines))
    print('Built 24 terrain supplement cells in',OUT)
if __name__=='__main__': build()
