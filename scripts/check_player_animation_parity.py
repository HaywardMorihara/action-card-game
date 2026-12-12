#!/usr/bin/env python3
"""Validate the standalone combined player resource and optional game parity.

Run from any directory: python3 scripts/check_player_animation_parity.py
Pass --root PATH to check an extracted pack using its project root layout.
Requires only the Python standard library; no Godot editor or cache is needed.
"""
from __future__ import annotations

import argparse
import re
import struct
import sys
from pathlib import Path

PACK = 'assets/art/asset_packs/rpg_asset_pack_v2.0'
RESOURCE = f'{PACK}/expansion/characters/player_complete_frames.tres'
DIRECTIONS = ('down', 'left', 'right', 'up')
NUMBER = r'[-+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][-+]?\d+)?'

# Expected standalone contract. In a checkout, the original sequences are
# additionally checked against Player.tscn rather than just this contract.
ORIGINAL = {
    'idle_down': ([0,1,2,1,2,3,4,5,2,3,4,5], [0,.5,1,1.5,2.2,2.3,2.4,2.5,2.6,3.2,3.3,3.4], 3.5, True),
    'idle_left': ([22,23,22,23,22,24,25,24,22,24,25,24], [0,.5,1,1.5,2.2,2.3,2.4,2.5,2.6,3.2,3.3,3.4], 3.5, True),
    'idle_right': ([26,27,26,27,26,28,29,28,26,28,29,28], [0,.5,1,1.5,2.2,2.30854,2.4,2.50854,2.6,3.20854,3.3,3.40854], 3.5, True),
    'idle_up': ([18,30,18,30], [0,.5,1,1.5], 2.0, True),
    'walk_down': ([15,16,17,14], [0,.2,.4,.6], .8, True),
    'walk_left': ([7,8,9,6], [0,.2,.4,.6], .8, True),
    'walk_right': ([11,12,13,10], [0,.2,.4,.6], .8, True),
    'walk_up': ([19,20,21,18], [0,.2,.4,.6], .8, True),
    # Player.tscn's final death key lies exactly at its 1.0s endpoint.
    # This SpriteFrames resource deliberately holds that image 0.1s longer.
    'death': ([31,32,33,34,35,36,37,38,39,40], [0,.1,.2,.3,.4,.5,.7,.8,.9,1], 1.1, False),
}
ACTION_SECONDS = {'cast': [.10,.15,.20,.15], 'hit': [.05,.10,.10,.10]}


def require(condition: bool, message: str) -> None:
    if not condition:
        raise ValueError(message)


def png_size(path: Path) -> tuple[int, int]:
    header = path.read_bytes()[:24]
    require(len(header) == 24 and header[:8] == b'\x89PNG\r\n\x1a\n' and header[12:16] == b'IHDR', f'{path}: invalid PNG header')
    return struct.unpack('>II', header[16:24])


def parse_resource(root: Path):
    path = root / RESOURCE
    text = path.read_text(encoding='utf-8')
    ext = dict((id, file) for file, id in re.findall(r'\[ext_resource type="Texture2D" path="res://([^"]+)" id="([^"]+)"\]', text))
    require(len(ext) == 3, 'combined player must have exactly three texture sources')
    require(ext == {'original': f'{PACK}/player/player-spritesheet.png', 'cast': f'{PACK}/expansion/characters/player_cast.png', 'hit': f'{PACK}/expansion/characters/player_hit.png'}, 'unexpected player texture bindings')
    sizes = {id: png_size(root / file) for id, file in ext.items()}
    require(sizes == {'original': (738,18), 'cast': (72,72), 'hit': (72,72)}, f'unexpected sheet sizes: {sizes}')
    atlas = {}
    for id, body in re.findall(r'\[sub_resource type="AtlasTexture" id="([^"]+)"\]\n(.*?)(?=\n\[|\Z)', text, re.S):
        source = re.search(r'atlas = ExtResource\("([^"]+)"\)', body)
        region = re.search(r'region = Rect2\((\d+),\s*(\d+),\s*(\d+),\s*(\d+)\)', body)
        require(source is not None and region is not None, f'{id}: invalid atlas entry')
        tex = source.group(1)
        require(tex in ext, f'{id}: unknown texture {tex}')
        x,y,w,h = map(int,region.groups())
        require((w,h) == (18,18) and x % 18 == 0 and y % 18 == 0 and x+w <= sizes[tex][0] and y+h <= sizes[tex][1], f'{id}: invalid or out-of-bounds frame region')
        require(id not in atlas, f'duplicate atlas id {id}')
        atlas[id] = (tex,x,y)
    anim = {}
    pattern = r'\{\s*"frames": \[(.*?)\],\s*"loop": (true|false),\s*"name": &"([^"]+)",\s*"speed": (' + NUMBER + r')\s*\}'
    for frame_text, loop, name, speed in re.findall(pattern,text,re.S):
        speed=float(speed)
        require(speed > 0, f'{name}: nonpositive animation speed')
        frames = [(id,float(dur)/speed) for dur,id in re.findall(r'\{\s*"duration": (' + NUMBER + r'),\s*"texture": SubResource\("([^"]+)"\)\s*\}',frame_text,re.S)]
        require(frames and name not in anim, f'{name}: empty or duplicate animation')
        require(all(id in atlas and duration > 0 for id,duration in frames), f'{name}: missing atlas entry or nonpositive duration')
        anim[name]=(loop=='true',frames)
    return atlas, anim


def expected_durations(times, length):
    return [(times[i+1] if i+1<len(times) else length)-t for i,t in enumerate(times)]


def check_sequence(anim, name, refs, durations, loop):
    require(name in anim, f'missing animation {name}')
    actual_loop,frames=anim[name]
    require(actual_loop == loop and len(frames) == len(refs), f'{name}: unexpected loop or frame count')
    for i,((ref,seconds),expected_ref,expected_seconds) in enumerate(zip(frames,refs,durations)):
        require(ref == expected_ref, f'{name} frame {i}: expected {expected_ref}, got {ref}')
        require(abs(seconds-expected_seconds)<1e-5, f'{name} frame {i}: expected {expected_seconds:.5f}s, got {seconds:.5f}s')


def check_internal(atlas, anim):
    names=set(ORIGINAL) | {f'{action}_{d}' for action in ACTION_SECONDS for d in DIRECTIONS}
    require(set(anim)==names, f'animation names differ: {set(anim)^names}')
    for name,(indices,times,length,loop) in ORIGINAL.items():
        refs=[f'original_{i}' for i in indices]
        check_sequence(anim,name,refs,expected_durations(times,length),loop)
        for ref,index in zip(refs,indices):
            require(atlas[ref]==('original',18*index,0), f'{ref}: wrong original frame region')
    for action,durations in ACTION_SECONDS.items():
        for row,direction in enumerate(DIRECTIONS):
            name=f'{action}_{direction}'; refs=[f'{name}_{i}' for i in range(4)]
            check_sequence(anim,name,refs,durations,False)
            for col,ref in enumerate(refs):
                require(atlas[ref]==(action,18*col,18*row), f'{ref}: wrong action frame region')
    print('PASS: standalone player resource: 17 animations, 98 frame entries, texture bounds, directions, timing and loops')


def parse_scene(path: Path):
    text=path.read_text(encoding='utf-8')
    chunks=re.findall(r'\[sub_resource type="Animation" id="([^"]+)"\]\n(.*?)(?=\n\[|\Z)',text,re.S)
    sub={}
    for id,body in chunks:
        times=re.search(r'"times": PackedFloat32Array\(([^)]*)\)',body)
        values=re.search(r'"values": \[([^]]*)\]',body)
        if not times or not values:
            continue
        numbers=lambda value: [float(x.strip()) for x in value.split(',') if x.strip()]
        length=re.search(r'^length = ('+NUMBER+r')',body,re.M)
        sub[id]=([int(x) for x in numbers(values.group(1))],numbers(times.group(1)),float(length.group(1)) if length else 1.0,'loop_mode = 1' in body)
    require('[sub_resource type="AnimationLibrary"' in text, 'Player.tscn has no AnimationLibrary')
    library=text.split('[sub_resource type="AnimationLibrary"',1)[1].split('\n[',1)[0]
    return {name:sub[id] for name,id in re.findall(r'"([^\"]+)": SubResource\("([^\"]+)"\)',library) if id in sub}


def check_game(root: Path, anim):
    scene=root/'world/player/Player.tscn'
    if not scene.is_file():
        print('SKIP: game-scene parity; world/player/Player.tscn is absent (standalone pack)')
        return
    world_texture=root/'world/player/player-spritesheet.png'
    require(world_texture.is_file(), 'game scene exists but its player spritesheet is missing')
    require(world_texture.read_bytes() == (root/f'{PACK}/player/player-spritesheet.png').read_bytes(), 'game and pack original player sheets differ')
    source=parse_scene(scene)
    for name in ORIGINAL:
        require(name in source, f'Player.tscn missing animation {name}')
        indices,times,length,loop=source[name]
        # Scene's last death key sits at its endpoint; the resource holds it 0.1s.
        if name=='death':
            require(abs(length-times[-1]) < 1e-5, 'death endpoint changed; review the final-hold exception')
            length=times[-1]+0.1
        check_sequence(anim,name,[f'original_{i}' for i in indices],expected_durations(times,length),loop)
    print('PASS: 9 original player sequences match Player.tscn indices, timing and loops; death final frame has documented 0.1s hold')


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root',type=Path,default=Path(__file__).resolve().parents[1],help='project root (default: parent of scripts/)')
    root=parser.parse_args().root.resolve()
    atlas,anim=parse_resource(root)
    check_internal(atlas,anim)
    check_game(root,anim)


if __name__=='__main__':
    try:
        main()
    except (OSError, ValueError, KeyError, struct.error) as exc:
        print(f'FAIL: {exc}',file=sys.stderr)
        sys.exit(1)
