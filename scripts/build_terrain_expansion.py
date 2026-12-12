#!/usr/bin/env python3
"""Make the 47 eight-neighbour terrain tiles; Pillow required."""
from pathlib import Path
import json
import random
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain'
P = ['#e4a672', '#b86f50', '#743f39', '#3f2832', '#9e2835', '#e53b44', '#fb922b', '#ffe762', '#63c64d', '#327345', '#193d3f', '#4f6781', '#afbfd2', '#ffffff', '#2ce8f4', '#0484d1']
RGB = [tuple(bytes.fromhex(x[1:])) + (255,) for x in P]
# clockwise from north: N, NE, E, SE, S, SW, W, NW
BITS = [1,2,4,8,16,32,64,128]
OFFSETS = [(0,-1),(1,-1),(1,0),(1,1),(0,1),(-1,1),(-1,0),(-1,-1)]

def normalize(mask):
    # A diagonal matters only at an interior corner with both side neighbours.
    for diagonal, a, b in [(2,1,4),(8,4,16),(32,16,64),(128,64,1)]:
        if not (mask & a and mask & b):
            mask &= ~diagonal
    return mask

MASKS=sorted({normalize(n) for n in range(256)})
assert len(MASKS)==47

def corner(x, y, side_x, side_y, diagonal):
    """Foreground occupancy in an 8x8 corner, coordinates from its vertex."""
    if side_x and side_y:
        return diagonal or x+y >= 3
    if side_x:
        return y >= 3
    if side_y:
        return x >= 3
    return x >= 3 and y >= 3 and x+y >= 8

def shape(mask):
    pix=[]
    for y in range(16):
        row=[]
        for x in range(16):
            if x<8 and y<8:
                v=corner(x,y,mask&64,mask&1,mask&128)
            elif x>=8 and y<8:
                v=corner(15-x,y,mask&4,mask&1,mask&2)
            elif x>=8 and y>=8:
                v=corner(15-x,15-y,mask&4,mask&16,mask&8)
            else:
                v=corner(x,15-y,mask&64,mask&16,mask&32)
            row.append(bool(v))
        pix.append(row)
    # Keep joins clean: the 47 logical shapes determine the contour. Small
    # intermittent material-colored clumps are drawn inside it separately.
    return pix

def mask_at(cells, x,y):
    m=0
    for bit,(dx,dy) in zip(BITS,OFFSETS):
        if (x+dx,y+dy) in cells: m |= bit
    return normalize(m)

def verify_edges():
    # Exhaust all 3x4 occupancy patches and compare the central horizontal
    # pair. Vertical follows by rotating the same exhaustive configurations.
    cells_all=[(x,y) for y in range(3) for x in range(4)]
    bg=[[False]*16 for _ in range(16)]
    for bits in range(1<<12):
        cells={p for i,p in enumerate(cells_all) if bits & (1<<i)}
        a=shape(mask_at(cells,1,1)) if (1,1) in cells else bg
        b=shape(mask_at(cells,2,1)) if (2,1) in cells else bg
        assert all(a[y][15] == b[y][0] for y in range(16)), (bits,a,b)
    print('Verified material joins across all 4096 local occupancy patterns')

# Hand-designed, material-specific clusters replace scattered single-pixel
# noise. Each triplet is (x offset, y offset, palette index). The muted marks
# evoke blades, pebbles and ripples while leaving generous quiet space.
MOTIFS = {
    9: [ [(0,0,8),(1,1,8),(1,2,8),(2,0,8)],
         [(0,1,10),(1,1,8),(2,0,8)] ],
    5: [ [(0,1,6),(1,1,6),(2,1,6),(3,1,6),(4,0,7),(5,0,7),(2,2,4)],
         [(0,1,4),(1,0,6),(2,0,6),(3,0,6),(4,1,6),(5,1,7)] ],
    8: [ [(0,0,9),(1,1,9),(1,2,9),(2,0,9)],
         [(0,0,9),(0,1,9),(1,2,9),(2,1,9)],
         [(0,0,9),(0,1,9),(1,1,9),(2,0,9)],
         [(0,1,9),(1,1,9),(1,0,9)] ],
    0: [ [(0,1,1),(1,1,1),(2,1,2),(1,0,1)],
         [(0,1,1),(1,0,1),(2,0,1),(2,1,2)] ],
    6: [ [(0,0,1),(1,0,1),(1,1,7),(2,1,7)],
         [(0,1,1),(1,0,7),(1,1,1),(2,0,7)] ],
    13: [[(0,0,12),(1,0,12),(1,1,14)],
         [(0,1,12),(1,1,12),(2,0,12)] ],
    11: [[(0,0,12),(1,0,12),(1,1,10),(2,1,10)],
         [(0,0,12),(1,0,12),(2,1,10),(3,1,10)] ],
    10: [[(0,1,9),(1,0,9),(1,1,9),(2,1,11)],
         [(0,0,11),(1,0,11),(1,1,9),(2,1,9)] ],
    15: [[(0,0,14),(1,0,14),(2,0,14),(1,2,14),(2,2,14)],
         [(0,1,14),(1,1,14),(2,1,14),(3,0,14)] ],
    7: [ [(0,0,0),(1,0,0),(1,1,0)],
         [(0,1,0),(1,1,0),(2,0,0)] ],
}

def paint_motifs(im, occupancy, material, matches_foreground, rng, force=False, motif_index=None):
    # About two cells in five get a single cluster; avoid tiling-edge pixels
    # and material seams. This makes busy regions the exception, not the rule.
    if not force and rng.randrange(5) >= 2:
        return
    choices=MOTIFS[material]
    # Flowers belong to separate decorations so they can be placed sparingly.
    motif = choices[rng.randrange(len(choices)) if motif_index is None else motif_index % len(choices)]
    for _ in range(6):
        x,y=rng.randint(2,10),rng.randint(2,10)
        if all(occupancy[y+dy][x+dx] == matches_foreground for dx,dy,_ in motif):
            px=im.load()
            for dx,dy,color in motif: px[x+dx,y+dy]=RGB[color]
            break

def paint_edge_clump(im, occupancy, material, rng):
    # Break up long edges with sparse isolated foreground-color clumps, not a
    # continuous outline. Never modify the outermost pixels of a tile.
    if rng.randrange(3):
        return
    candidates=[]
    for y in range(2,14):
        for x in range(2,14):
            if occupancy[y][x] and any(not occupancy[yy][xx] for xx,yy in ((x-1,y),(x+1,y),(x,y-1),(x,y+1))):
                candidates.append((x,y))
    if not candidates:
        return
    x,y=rng.choice(candidates)
    accent={8:9, 9:8, 5:6, 6:1, 13:12, 10:9, 15:14}[material]
    px=im.load(); px[x,y]=RGB[accent]
    for dx,dy in rng.sample([(1,0),(-1,0),(0,1),(0,-1)],4):
        xx,yy=x+dx,y+dy
        if 1 <= xx <= 14 and 1 <= yy <= 14 and occupancy[yy][xx]:
            px[xx,yy]=RGB[accent]
            break

def paint_molten(im, occupancy, rng):
    # Red crust and yellow highlights cross a brighter orange pool. Keep the
    # material edge uniform and all marks within the occupied lava region.
    motifs=[[(0,0,5),(1,0,5),(2,0,5),(3,1,7),(4,1,7)],
            [(0,1,4),(1,1,5),(2,1,5),(3,0,7),(4,0,7)]]
    for _ in range(3):
        x,y=rng.randint(2,9),rng.randint(2,11)
        motif=rng.choice(motifs)
        if all(occupancy[y+dy][x+dx] for dx,dy,_ in motif):
            for dx,dy,color in motif: im.putpixel((x+dx,y+dy),RGB[color])

def draw(mask, foreground, background, fg_accents, bg_accents, salt, molten=False):
    s=shape(mask)
    im=Image.new('RGBA',(16,16),RGB[background]); px=im.load()
    for y in range(16):
        for x in range(16):
            if s[y][x]: px[x,y]=RGB[foreground]
    rng=random.Random(salt*1000+mask)
    if molten:
        paint_molten(im,s,rng)
        paint_edge_clump(im,s,foreground,rng)
    elif mask == 255:
        if salt % 4 in (0,2):
            paint_motifs(im,s,foreground,True,rng,force=True,motif_index=salt//2)
    else:
        paint_motifs(im,s,foreground,True,rng)
        paint_edge_clump(im,s,foreground,rng)
    paint_motifs(im,s,background,False,rng)
    return im

# A matched pair is foreground terrain, background terrain and accent colors.
# Opaque sheets can be used on a single tile layer.
PAIRS={
    'grass_earth': (8,0,[9],[1]),
    'autumn_earth': (6,0,[1,7],[1]),
    'snow_earth': (13,0,[12,14],[1]),
    'grass_stone': (8,11,[9],[12]),
    'cave_stone': (10,11,[9],[12]),
    'water_sand': (15,7,[14],[0]),
    'water_stone': (15,11,[14],[12]),
    'forest_earth': (9,0,[8],[1]),
    'marsh_water': (9,10,[8],[11]),
    'water_grass': (15,8,[14],[9]),
    'snow_stone': (13,11,[12,14],[12]),
    'lava_cave': (6,10,[5,7],[9,11]),
}

def build():
    OUT.mkdir(parents=True,exist_ok=True)
    verify_edges()
    for index,(name,(fg,bg,fa,ba)) in enumerate(PAIRS.items()):
        atlas=Image.new('RGBA',(128,384),(0,0,0,0))
        for variant in range(4):
            for i,mask in enumerate(MASKS):
                atlas.paste(draw(mask,fg,bg,fa,ba,index*4+variant+1,name=='lava_cave'),((i%8)*16,(variant*6+i//8)*16))
        atlas.save(OUT/(name+'.png'))
    materials = {
        'grass': (8, [9]), 'earth': (0, [1]),
        'autumn': (6, [1, 7]), 'snow': (13, [12, 14]),
        'stone': (11, [12]), 'cave': (10, [9]),
        'water': (15, [14]), 'sand': (7, [0]),
        'forest': (9, [8,10]), 'lava': (6, [5,7]),
        'marshwater': (10, [11]),
    }
    for j, (name, (color, accents)) in enumerate(materials.items()):
        variants=Image.new('RGBA',(64,16),(0,0,0,0))
        for i in range(4):
            tile=Image.new('RGBA',(16,16),RGB[color]); px=tile.load()
            rng=random.Random(17000+j*23+i)
            occupancy=[[True]*16 for _ in range(16)]
            if i >= 2 and name != 'lava':
                paint_motifs(tile,occupancy,color,True,rng,force=True,motif_index=i)
            if name == 'lava':
                paint_molten(tile,occupancy,rng)
            variants.paste(tile,(i*16,0))
        variants.save(OUT/(name+'_ground.png'))
    meta={'cell_size':[16,16],'columns':8,'rows':24,'variant_count':4,'rows_per_variant':6,'bit_order':dict(zip(['N','NE','E','SE','S','SW','W','NW'],BITS)),
          'mask_to_atlas':{str(mask):[i%8,i//8] for i,mask in enumerate(MASKS)},'pairs':list(PAIRS)}
    (OUT/'atlas.json').write_text(json.dumps(meta,indent=2)+'\n')

if __name__=='__main__': build()
