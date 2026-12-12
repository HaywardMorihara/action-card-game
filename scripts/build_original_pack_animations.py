#!/usr/bin/env python3
"""Create Godot SpriteFrames from the supplied original CC0 PNG strips."""
from hashlib import sha256
from pathlib import Path
import struct

ROOT = Path(__file__).resolve().parents[1]
PACK = 'assets/art/asset_packs/rpg_asset_pack_v2.0'
BASE = ROOT / PACK
OUT = BASE / 'original_animations/sprite_frames.tres'
# Paths, original image sizes, cell sizes, horizontal/vertical layout and SHA-256.
SOURCES = {
    'fireball': ('attacks/fireball.png', (144,16), (16,16), 'h', '1b07838f5ed6b26352ac84a4a7cfcbddf66efdd6f3f2c5dff76f0f3c59d45eea'),
    'chest': ('interactives/treasure_chest.png', (51,17), (17,17), 'h', '26a075cf1eed0bbe79c101c3c4815290f6bb5a577936ee86fccf60c64485ce39'),
    'draw': ('pickups/draw_pickup.png', (48,16), (16,16), 'h', 'aecb8aca5d4ef292c15a65cf5f8720225feafde0426af818426de735abc4249a'),
    'chocolate': ('decoratives/christmas/hot-chocolate.png', (32,8), (8,8), 'h', 'e00a2d4a4fe12408f7c2a883ae0d71505c1f554c6de58c51586db45e8b139026'),
    'lights': ('decoratives/christmas/christmas-lights.png', (32,48), (16,16), 'v', 'b0ba2048066f37abc770fc91e0284c4c55319b792651b4a4198bea9eed2ca978'),
}
# name, source, indices, seconds/frame, loop. Chest's endpoint at 0.2s
# is a named static state selected after the two-frame transition finishes.
ANIMATIONS = [
    ('fireball_flying', 'fireball', [0,1,2,3], .05, True),
    ('fireball_exploding', 'fireball', [4,5,6,7,8], .05, False),
    ('chest_closed', 'chest', [0], 1.0, False),
    ('chest_opening', 'chest', [0,1], .1, False),
    ('chest_open', 'chest', [2], 1.0, False),
    ('chest_closing', 'chest', [2,1], .1, False),
    ('draw_pickup_idle', 'draw', [0,1,2,1], .2, True),
    ('hot_chocolate_idle', 'chocolate', [0,1,2,3], .2, True),
    ('christmas_lights_idle', 'lights', [0,1,2], .5, True),
]

def dimensions(data):
    if data[:8] != b'\x89PNG\r\n\x1a\n' or data[12:16] != b'IHDR':
        raise ValueError('Not a PNG')
    return struct.unpack('>II',data[16:24])

for key, (path, size, _, _, expected_hash) in SOURCES.items():
    data=(BASE/path).read_bytes()
    if sha256(data).hexdigest() != expected_hash or dimensions(data) != size:
        raise ValueError(f'Original source {path} has changed; verify before building')

regions = list(dict.fromkeys((source, i) for _,source,indices,_,_ in ANIMATIONS for i in indices))
lines=[f'[gd_resource type="SpriteFrames" load_steps={1+len(SOURCES)+len(regions)} format=3]', '']
for key,(path,_,_,_,_) in SOURCES.items():
    lines.append(f'[ext_resource type="Texture2D" path="res://{PACK}/{path}" id="{key}"]')
lines.append('')
for source, index in regions:
    _,_,(w,h),orientation,_=SOURCES[source]
    x,y=(index*w,0) if orientation=='h' else (0,index*h)
    lines += [f'[sub_resource type="AtlasTexture" id="{source}_{index}"]',
              f'atlas = ExtResource("{source}")',f'region = Rect2({x}, {y}, {w}, {h})','']
lines += ['[resource]','animations = [']
for name,source,indices,seconds,loop in ANIMATIONS:
    lines += ['{','"frames": [']
    for index in indices:
        lines += ['{','"duration": 1.0,',f'"texture": SubResource("{source}_{index}")','},']
    lines += ['],',f'"loop": {str(loop).lower()},',f'"name": &"{name}",',f'"speed": {1/seconds:.12g}','},']
lines += [']','']
OUT.parent.mkdir(parents=True,exist_ok=True)
OUT.write_text('\n'.join(lines))
print(f'Wrote {OUT.relative_to(ROOT)}')
