#!/usr/bin/env python3
"""Generate the ACG card illustration set; requires Pillow.

Each illustration starts at 27x29, is scaled at 2x nearest-neighbor, and gets
a few native-resolution accents on the 54x58 canvas used by the card scenes.
"""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / 'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/cards'
P = ['#e4a672','#b86f50','#743f39','#3f2832','#9e2835','#e53b44','#fb922b','#ffe762','#63c64d','#327345','#193d3f','#4f6781','#afbfd2','#ffffff','#2ce8f4','#0484d1']

def poly(d, points, c): d.polygon(points, fill=P[c])
def rect(d, box, c): d.rectangle(box, fill=P[c])
def ellipse(d, box, c): d.ellipse(box, fill=P[c])
def line(d, points, c, w=1): d.line(points, fill=P[c], width=w)

def background(theme, style=0):
    im=Image.new('RGBA',(27,29),P[theme[0]]); d=ImageDraw.Draw(im)
    # Different quiet settings leave space around the main silhouette.
    if style == 0:
        poly(d,[(0,23),(0,19),(6,21),(11,18),(17,21),(23,19),(26,20),(26,28),(0,28)],theme[1])
    elif style == 1:
        poly(d,[(0,29),(0,24),(5,21),(10,23),(16,20),(22,22),(26,19),(26,29)],theme[1])
        rect(d,(2,25,5,25),theme[2]); rect(d,(21,24,23,24),theme[2])
    elif style == 2:
        poly(d,[(0,0),(4,0),(0,14)],theme[1]); poly(d,[(27,3),(27,18),(23,0)],theme[1])
        rect(d,(0,26,26,28),theme[1])
    elif style == 3:
        rect(d,(0,24,26,28),theme[1]); rect(d,(3,23,7,23),theme[2]); rect(d,(20,25,23,25),theme[2])
    elif style == 4:
        poly(d,[(0,28),(0,24),(5,25),(5,23),(10,24),(16,23),(20,25),(26,22),(26,28)],theme[1])
    else:
        poly(d,[(0,0),(2,0),(0,8)],theme[1]); poly(d,[(27,0),(25,0),(27,8)],theme[1])
    return im,d

def glow(d,x,y,color=7):
    line(d,[(x,y-2),(x,y+2)],color); line(d,[(x-2,y),(x+2,y)],color)

def return_arrow(d, x, y):
    # An open left-pointing return path, distinct from a medical plus.
    line(d, [(x+5,y),(x+6,y+1),(x+6,y+3),(x+5,y+4),(x+1,y+4)], 7)
    line(d, [(x+3,y+2),(x+1,y+4),(x+3,y+6)], 7)

def bolt(d,points,base=14,light=13):
    poly(d,points,base)
    line(d,[points[0],points[2]],light)

def bottle(d, liquid, glass=12):
    rect(d,(11,4,15,6),2); rect(d,(11,7,15,9),glass)
    poly(d,[(10,9),(16,9),(19,13),(19,22),(17,24),(9,24),(7,22),(7,13)],glass)
    poly(d,[(9,15),(17,15),(17,21),(16,22),(10,22),(9,21)],liquid)
    rect(d,(10,11,11,17),13); rect(d,(12,19,14,20),7)

def leaves(d,x,y):
    line(d,[(x,y),(x,y-9)],9,2)
    poly(d,[(x,y-5),(x-6,y-10),(x-7,y-13),(x-3,y-13),(x,y-10)],8)
    poly(d,[(x,y-6),(x+4,y-12),(x+7,y-12),(x+6,y-9),(x+1,y-6)],9)

images={}
# Flame bends in the direction of travel. Streaks sit behind the leading mass.
im,d=background((3,2,4),5); line(d,[(1,24),(7,19),(12,17)],4,2); line(d,[(1,18),(6,14),(11,13)],6); line(d,[(5,26),(11,23),(15,20)],6)
poly(d,[(5,19),(9,12),(15,9),(18,4),(20,8),(24,8),(25,13),(23,20),(17,24),(11,24)],4)
poly(d,[(8,18),(12,12),(17,11),(20,7),(22,11),(24,12),(22,18),(18,22),(12,22)],5)
poly(d,[(11,18),(15,13),(20,12),(21,16),(19,20),(15,21)],6); poly(d,[(15,17),(18,14),(20,15),(19,18),(17,19)],7)
images['fireball']=im
# Lightning: an asymmetric strike over a distant landscape.
im,d=background((10,11,12),2); poly(d,[(15,2),(7,14),(12,14),(9,25),(21,10),(15,11),(19,2)],15); poly(d,[(15,4),(10,12),(14,12),(12,20),(18,12),(14,13),(17,4)],14); glow(d,5,8,12); glow(d,22,17,14); images['lightning_bolt']=im
# A card passing through a split portal.
im,d=background((10,11,9),5); poly(d,[(4,6),(16,5),(16,9),(11,12),(8,20),(5,21)],12); poly(d,[(6,8),(14,7),(14,8),(9,12),(7,18),(6,19)],13); poly(d,[(12,14),(17,11),(18,19),(9,21)],12); poly(d,[(12,16),(16,14),(16,18),(11,19)],13); poly(d,[(19,7),(22,5),(23,8),(20,10)],14); rect(d,(20,12,22,13),12); rect(d,(23,3,24,4),14); images['banish']=im
# A dangerous berry sprig, readable without relying on pink.
im,d=background((10,9,8),1); line(d,[(12,25),(13,8),(17,4)],8,2); poly(d,[(13,16),(7,12),(5,9),(10,10),(13,13)],8); poly(d,[(14,11),(19,6),(22,6),(20,10),(14,13)],8)
for x,y in [(9,18),(16,16),(18,21)]: ellipse(d,(x-3,y-3,x+2,y+2),4); ellipse(d,(x-2,y-2,x,y),5)
images['belladonna']=im
# A horned mask with warm, forceful lighting.
im,d=background((3,4,2),2); poly(d,[(6,6),(9,10),(17,10),(20,6),(21,15),(19,22),(14,25),(8,22),(6,16)],4); poly(d,[(8,8),(11,12),(17,12),(19,8),(19,18),(16,21),(10,21),(8,18)],5); poly(d,[(9,14),(12,15),(10,17)],7); poly(d,[(18,14),(15,15),(17,17)],7); rect(d,(11,20,16,21),2); glow(d,4,6,6); images['berzerker']=im
# A gravity well, built as offset masses rather than a repeated thin ring.
im,d=background((3,10,11),5); poly(d,[(2,10),(5,6),(10,4),(17,5),(21,8),(24,8),(22,12),(18,11),(15,8),(10,8),(7,11),(8,16),(5,15)],11); poly(d,[(24,15),(21,21),(16,24),(9,23),(5,20),(3,20),(5,17),(9,18),(12,20),(17,19),(19,16)],15); poly(d,[(8,11),(11,9),(16,9),(19,12),(18,17),(15,19),(10,18),(8,16)],3); poly(d,[(3,12),(6,10),(8,12),(6,14)],14); poly(d,[(18,18),(21,16),(23,17),(20,20)],14); poly(d,[(4,10),(7,7),(11,6),(14,7),(10,8),(7,10)],12); poly(d,[(15,20),(18,19),(20,16),(22,16),(20,20),(16,22)],14); images['dark_hole']=im
im,d=background((3,4,2),3); bottle(d,5); poly(d,[(13,13),(10,17),(11,20),(14,21),(16,19),(16,17)],4); rect(d,(12,17,13,18),6); images['dragons_blood']=im
# One forward-leaning boot and speed marks.
im,d=background((10,9,8),4); line(d,[(2,10),(8,10)],8); line(d,[(1,14),(7,14)],8); line(d,[(3,18),(8,18)],7); poly(d,[(11,5),(18,5),(18,16),(22,18),(23,21),(21,23),(10,23),(8,21),(10,17)],2); poly(d,[(12,6),(17,6),(17,17),(20,19),(21,21),(10,21),(11,17)],0); rect(d,(10,22,22,23),1); line(d,[(12,9),(16,9)],7); images['fast_feet']=im
# A glass syringe at a diagonal with a clearly visible needle.
im,d=background((10,11,12),5); line(d,[(18,7),(23,2)],12); line(d,[(5,23),(8,20)],13,2); poly(d,[(7,18),(16,9),(20,13),(11,22)],12); poly(d,[(9,18),(16,11),(18,13),(11,20)],14); line(d,[(15,7),(21,13)],13,2); line(d,[(5,19),(9,23)],12,2); rect(d,(2,3,6,9),12); rect(d,(3,4,5,8),15); rect(d,(5,5,9,11),13); rect(d,(6,6,8,10),15); images['injection']=im
# Mandrake: crown, face, two root legs.
im,d=background((10,9,8),0); leaves(d,13,13); poly(d,[(9,12),(17,12),(18,18),(16,20),(18,24),(15,24),(13,21),(11,24),(8,24),(10,19),(8,17)],0); rect(d,(10,14,11,15),2); rect(d,(15,14,16,15),2); line(d,[(12,18),(14,18)],1); images['mandrake_root']=im
im,d=background((10,9,8),4); rect(d,(10,3,16,5),2); rect(d,(11,6,15,9),12); poly(d,[(10,9),(16,9),(20,15),(19,21),(16,24),(10,24),(7,21),(6,15)],12); poly(d,[(8,16),(18,16),(17,21),(15,22),(10,22),(9,21)],8); rect(d,(9,12,10,17),13); return_arrow(d,19,5); images['potion']=im
# Bandage roll across a soft pale square of cloth.
im,d=background((2,1,0),3); rect(d,(3,11,23,18),12); rect(d,(4,10,22,17),13); rect(d,(10,11,16,17),0); rect(d,(11,12,15,16),7); rect(d,(6,12,6,12),1); rect(d,(8,15,8,15),1); rect(d,(19,12,19,12),1); rect(d,(21,15,21,15),1); return_arrow(d,18,3); images['quick_bandage']=im
# Two distinct stacked cards and a sweeping arrow for rearranging a hand.
im,d=background((10,11,12),5); poly(d,[(4,5),(12,4),(14,16),(6,17)],0); poly(d,[(6,7),(11,6),(12,14),(7,15)],1); poly(d,[(10,9),(18,9),(18,21),(10,21)],12); rect(d,(12,11,16,18),15); line(d,[(5,21),(9,24),(17,25),(22,22)],7,2); poly(d,[(18,18),(25,18),(24,25)],7); images['regroup']=im
# Three narrow separate strikes distinguish thunderbolt from lightning_bolt.
im,d=background((3,11,12),2);
for dx,dy in [(0,0),(8,2),(15,-1)]:
    poly(d,[(5+dx,4+dy),(1+dx,13+dy),(4+dx,13+dy),(2+dx,22+dy),(9+dx,11+dy),(6+dx,11+dy),(9+dx,4+dy)],7)
    line(d,[(6+dx,5+dy),(3+dx,12+dy)],13)
images['thunderbolt']=im

OUT.mkdir(parents=True,exist_ok=True)
# Native-pixel accents connect the larger color masses to the original card frame.
accents = {
    'banish': [(16,17,12),(18,16,12),(43,12,13)],
    'belladonna': [(17,34,6),(31,30,6),(36,40,6)],
    'berzerker': [(20,29,13),(34,29,13),(26,41,6)],
    'dark_hole': [(13,19,12),(37,38,12),(42,32,14)],
    'dragons_blood': [(20,25,13),(21,29,13),(29,36,7)],
    'fast_feet': [(26,14,13),(27,15,13),(36,40,7)],
    'fireball': [(35,29,13),(37,27,13),(27,35,7),(11,35,6)],
    'injection': [(28,24,13),(30,22,13),(34,18,13)],
    'lightning_bolt': [(29,10,13),(25,19,13),(31,28,13)],
    'mandrake_root': [(24,25,13),(31,26,13),(27,34,1)],
    'potion': [(20,25,13),(20,29,13),(30,39,7)],
    'quick_bandage': [(14,25,1),(18,30,1),(39,25,1),(43,30,1)],
    'regroup': [(15,15,13),(25,23,13),(42,40,13)],
    'thunderbolt': [(10,15,13),(25,19,13),(40,15,13)],
}
for name,im in images.items():
    final = im.resize((54,58),Image.Resampling.NEAREST)
    for x,y,color in accents[name]: final.putpixel((x,y),tuple(bytes.fromhex(P[color][1:]))+(255,))
    final.save(OUT/(name+'.png'))
print('Built',len(images),'card illustrations in',OUT)
