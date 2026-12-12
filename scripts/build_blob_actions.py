#!/usr/bin/env python3
"""Draw supplementary 16x16 blob animation strips, derived from original's palette and silhouette."""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / 'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/characters'
OUT.mkdir(parents=True, exist_ok=True)
PALETTE = {'dark':'#3f2832','red_shadow':'#9e2835','red':'#e53b44','orange':'#fb922b','cream':'#ffe762','white':'#ffffff'}
C={k:tuple(bytes.fromhex(v[1:]))+(255,) for k,v in PALETTE.items()}
DIRECTIONS=('down','left','right','up')

def blob(w,h,ground, direction, *, eye='open', shine=True, body_color='red', x_shift=0):
    """Pixel-cluster silhouette; w is even, h includes top and bottom rows."""
    im=Image.new('RGBA',(16,16)); d=ImageDraw.Draw(im)
    x=(16-w)//2+x_shift; r=x+w-1; y=ground-h+1
    assert 0 <= x <= r < 16 and 0 <= y <= ground < 16
    # flat clusters produce a soft round profile without a black contour.
    d.rectangle((x+2,y,r-2,ground),fill=C[body_color])
    d.rectangle((x+1,y+1,r-1,ground-1),fill=C[body_color])
    if h >= 6: d.rectangle((x,y+3,r,ground-2),fill=C[body_color])
    d.rectangle((x+2,ground-1,r-2,ground),fill=C['red_shadow'])
    if shine and h>=5:
        d.line((x+3,y+1,x+5,y+1), fill=C['orange'])
        d.point((x+2,y+2),fill=C['orange'])
    eyey=min(ground-3,y+max(3,h//2))
    if direction=='down': xs=[6,9]
    elif direction=='left': xs=[4,7]
    elif direction=='right': xs=[8,11]
    else: xs=[]
    # The far-facing side has no eyes. On a narrow shape keep eyes inside.
    xs=[max(x+1,min(r-1,p+x_shift)) for p in xs]
    if eye=='open':
        for p in xs: d.line((p,eyey,p, min(ground-2,eyey+1)),fill=C['dark'])
    elif eye=='squint':
        for p in xs: d.line((p,eyey,min(r-1,p+1),eyey),fill=C['dark'])
    elif eye=='hurt':
        for p in xs:
            d.point((p,eyey),fill=C['dark']);d.point((min(r-1,p+1),eyey+1),fill=C['dark'])
    return im

def transform_frame(kind, index, direction):
    if kind=='idle':
        # Subtle breathing; full grounded poses avoid foot sliding.
        w,h=[(12,11),(12,10),(12,11),(12,12)][index]
        return blob(w,h,14,direction)
    if kind=='move':
        # squash, lift, stretch, land; all directions use the same volume language.
        w,h,g=[(14,8,14),(12,11,13),(10,13,12),(12,10,14)][index]
        return blob(w,h,g,direction)
    if kind=='attack':
        # Warning, gathering lift, direction-specific lunge, landing, recovery.
        w,h,g=[(14,8,14),(10,13,14),(10,11,13),(14,9,14),(12,11,14)][index]
        shift=0
        if index==2:
            if direction=='down': g=15
            elif direction=='up': g=11
            elif direction=='left': shift=-2
            else: shift=2
        im=blob(w,h,g,direction,eye='squint' if index in (0,1,2) else 'open',x_shift=shift)
        d=ImageDraw.Draw(im)
        if index==1:
            d.point((2,4),fill=C['cream']); d.point((13,4),fill=C['cream'])
        if index==2:
            # Two trailing flecks communicate movement while keeping a clear silhouette.
            trails={'down':[(4,2),(11,2)], 'up':[(4,14),(11,14)],
                    'left':[(14,6),(14,9)], 'right':[(1,6),(1,9)]}
            d.point(trails[direction],fill=C['orange'])
        return im
    if kind=='hit':
        # recoil, light flash, settle.
        w,h=[(14,9),(10,12),(12,10)][index]
        im=blob(w,h,14,direction,eye='hurt' if index!=1 else 'squint',
                shine=index!=1,body_color='orange' if index==1 else 'red')
        if index==1:
            d=ImageDraw.Draw(im); d.line((5,4,7,4),fill=C['cream'])
        return im
    if kind=='death':
        if index<3:
            w,h=[(12,11),(14,8),(14,5)][index]
            return blob(w,h,14,direction,eye='squint',shine=index<2)
        im=Image.new('RGBA',(16,16)); d=ImageDraw.Draw(im)
        if index==3:
            d.rectangle((3,12,12,13),fill=C['red_shadow']); d.line((5,11,10,11),fill=C['red']); d.point([(2,10),(13,9)],fill=C['orange'])
        # index 4 deliberately transparent so the sprite clears on the final frame.
        return im
    raise ValueError(kind)

def build(kind,n):
    out=Image.new('RGBA',(16*n,16*len(DIRECTIONS)))
    for row,direction in enumerate(DIRECTIONS):
        for col in range(n): out.paste(transform_frame(kind,col,direction),(16*col,16*row))
    out.save(OUT / ('blob_'+kind+'.png'))
for name,n in [('idle',4),('move',4),('attack',5),('hit',3),('death',5)]: build(name,n)
print('Built blob animation sheets in', OUT)

# The reference resource exposes named animations for AnimatedSprite2D.
# The art remains usable independently of Godot.
animations = {
    'idle': (4, 10, [2, 2, 2, 2], True),
    'move': (4, 10, [1, 1, 1, 1], True),
    'attack': (5, 20, [6, 5, 2, 3, 4], False),
    'hit': (3, 20, [2, 2, 2], False),
    'death': (5, 10, [1, 2, 2, 2, 1], False),
}
lines = ['[gd_resource type="SpriteFrames" load_steps=90 format=3]', '']
for kind in animations:
    lines.append(f'[ext_resource type="Texture2D" path="res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/characters/blob_{kind}.png" id="{kind}"]')
lines.append('')
for kind,(count, speed, durations, loop) in animations.items():
    for row, direction in enumerate(DIRECTIONS):
        for col in range(count):
            lines += [f'[sub_resource type="AtlasTexture" id="{kind}_{direction}_{col}"]',
                      f'atlas = ExtResource("{kind}")', f'region = Rect2({col*16}, {row*16}, 16, 16)', '']
lines += ['[resource]', 'animations = [']
for kind,(count,speed,durations,loop) in animations.items():
    for direction in DIRECTIONS:
        lines += ['{', '"frames": [']
        for col in range(count):
            lines += ['{', f'"duration": {durations[col]}.0,', f'"texture": SubResource("{kind}_{direction}_{col}")', '},']
        lines += ['],', f'"loop": {str(loop).lower()},', f'"name": &"{kind}_{direction}",', f'"speed": {speed}.0', '},']
lines += [']', '']
(OUT/'blob_sprite_frames.tres').write_text('\n'.join(lines))
# Optional white shadow mask; tint black at half opacity and place under actor.
shadow=Image.new('RGBA',(16,16));d=ImageDraw.Draw(shadow)
d.rectangle((2,14,13,14),fill=C['white'])
d.rectangle((3,15,12,15),fill=C['white'])
shadow.save(OUT/'blob_action_shadow.png')
