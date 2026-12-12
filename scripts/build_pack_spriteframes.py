#!/usr/bin/env python3
"""Build Godot 4 SpriteFrames and verification manifest for pack sheets."""
from pathlib import Path
import json
import struct

ROOT = Path(__file__).resolve().parents[1]
PACK = 'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion'
BASE = ROOT / PACK

# name, source sheet, cell width/height, source frame indices, seconds/frame,
# loop. Static states use one frame, an arbitrary 1-second duration and no loop.
def a(name, sheet, size, indices, seconds, loop=False):
    return dict(name=name, sheet=sheet, size=size, indices=list(indices), seconds=seconds, loop=loop)

def strip(name, count, seconds, loop=False, size=16):
    return a(name, name, size, range(count), seconds, loop)

SETS = {
    'ui': [strip('target_reticle',4,.15,True)],
    'ambient': [
        strip('water_loop',4,.3,True), strip('marsh_reeds',4,.25,True),
        strip('grass_wind',4,.2,True), strip('autumn_leaves',16,.25,True),
        strip('snowfall',16,.2,True), strip('fireflies',4,.4,True),
    ],
    'card_effects': [
        strip('card_draw',5,.1), strip('card_recover',5,.1),
        strip('card_banish',5,.1), strip('ingredient_mix',5,.12),
        strip('speed_dust',4,.12,True), strip('dark_hole_core',4,.15,True,32),
        strip('action_rejected',4,.12),
    ],
    'gameplay': [
        a('cache_closed','cache_open',16,[0],1),
        a('cache_opening','cache_open',16,range(1,6),.12),
        a('cache_open','cache_open',16,[5],1),
        strip('reward_draw',4,.18,True), strip('reward_heal',4,.18,True),
        strip('reward_new_card',4,.18,True),
        a('garden_seed','garden_states',16,[0],1),
        a('garden_dry_sprout','garden_states',16,[1],1),
        a('garden_watered_sprout','garden_states',16,[2],1),
        a('garden_flower','garden_states',16,[3],1),
        a('seal_closed','seal_states',16,[0],1),
        a('seal_flash','seal_states',16,[1],.15),
        a('seal_open','seal_states',16,[2],1),
        strip('water_cast',6,.1), strip('lightning_strike',5,.08),
        strip('hit_impact',4,.08), strip('heal_glimmer',4,.15,True),
        strip('attack_telegraph',4,.12,True),
    ],
}

def png_dimensions(path):
    with path.open('rb') as f:
        header = f.read(24)
    if len(header)!=24 or header[:8]!=b'\x89PNG\r\n\x1a\n' or header[12:16]!=b'IHDR':
        raise ValueError(f'Invalid PNG: {path}')
    return struct.unpack('>II',header[16:24])

def build(category, entries):
    dirname=BASE/category
    sources=list(dict.fromkeys(e['sheet'] for e in entries))
    for e in entries:
        w,h=png_dimensions(dirname/(e['sheet']+'.png'))
        assert h==e['size'] and w % e['size']==0 and min(e['indices'])>=0
        assert max(e['indices']) < w//e['size'], (category,e['name'])
    frames=sum(len(e['indices']) for e in entries)
    lines=[f'[gd_resource type="SpriteFrames" load_steps={1+len(sources)+frames} format=3]','']
    for source in sources:
        lines.append(f'[ext_resource type="Texture2D" path="res://{PACK}/{category}/{source}.png" id="{source}"]')
    lines.append('')
    for e in entries:
        for number,index in enumerate(e['indices']):
            size=e['size']
            lines.extend([f'[sub_resource type="AtlasTexture" id="{e["name"]}_{number}"]',
                          f'atlas = ExtResource("{e["sheet"]}")',
                          f'region = Rect2({index*size}, 0, {size}, {size})',''])
    lines.extend(['[resource]','animations = ['])
    for e in entries:
        lines.extend(['{','"frames": ['])
        for number in range(len(e['indices'])):
            lines.extend(['{','"duration": 1.0,',f'"texture": SubResource("{e["name"]}_{number}")','},'])
        lines.extend(['],',f'"loop": {str(e["loop"]).lower()},',f'"name": &"{e["name"]}",',f'"speed": {1/e["seconds"]:.12g}','},'])
    lines.extend([']',''])
    (dirname/'sprite_frames.tres').write_text('\n'.join(lines))

for category,entries in SETS.items():
    build(category,entries)
(BASE/'sprite_frames_manifest.json').write_text(json.dumps({'pack':PACK,'sets':SETS},indent=2)+'\n')
print('Built four SpriteFrames resources and verification manifest')
