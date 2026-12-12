#!/usr/bin/env python3
"""Deterministically generate Godot 4.3 modular TileSets and their manifest."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BASE = 'res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion'
ARCH = f'{BASE}/architecture'
STRUCT = f'{BASE}/structures'

def grid(w, h, omit=()):
    return [[x,y] for y in range(h) for x in range(w) if (x,y) not in omit]

def source(source_id, texture, cells):
    return {'id': source_id, 'texture': texture, 'cells': cells}

specs = [
    {'name':'Architecture', 'resource':f'{ARCH}/ArchitectureTileSet.tres', 'sources':[
        source(0, f'{ARCH}/exterior.png', [[x,0] for x in range(9)] + [[x,y] for y in (1,2) for x in range(6)]),
        source(1, f'{ARCH}/interior.png', [[x,y] for y in (0,2) for x in range(5)] + [[x,1] for x in range(3)]),
        source(2, f'{ARCH}/furniture.png', [[0,0],[1,0],[0,1],[1,1],[2,0],[3,0],[4,0],[5,0],[5,1],[6,0]])
    ]},
    {'name':'Structures', 'resource':f'{STRUCT}/StructuresTileSet.tres', 'sources':[
        source(i, f'{STRUCT}/{name}.png', grid(3,3)) for i,name in enumerate([
            'cliff_grass','cliff_grass_alt1','cliff_grass_alt2',
            'cliff_cave','cliff_cave_alt1','cliff_cave_alt2',
            'ruin_wall','ruin_wall_alt1','ruin_wall_alt2',
            'ruin_stairs','cave_entrance'])
    ] + [source(11,f'{STRUCT}/ruin_gate.png',grid(3,3,((1,1),(1,2)))),
         source(12,f'{STRUCT}/ruin_columns.png',grid(2,2)),
         source(13,f'{STRUCT}/ruin_floor.png',grid(4,1))]}
]

def local(path):
    assert path.startswith('res://')
    return ROOT / path[len('res://'):]

def emit(spec):
    sources = spec['sources']
    lines=[f'[gd_resource type="TileSet" load_steps={2*len(sources)+1} format=3]', '']
    for s in sources:
        sid=s['id']; lines.append(f'[ext_resource type="Texture2D" path="{s["texture"]}" id="tex_{sid}"]')
    lines.append('')
    for s in sources:
        sid=s['id']; lines += [f'[sub_resource type="TileSetAtlasSource" id="atlas_{sid}"]',
                               f'texture = ExtResource("tex_{sid}")',
                               'texture_region_size = Vector2i(16, 16)']
        for x,y in s['cells']:
            lines.append(f'{x}:{y}/0 = 0')
        lines.append('')
    lines += ['[resource]','tile_size = Vector2i(16, 16)']
    for s in sources: lines.append(f'sources/{s["id"]} = SubResource("atlas_{s["id"]}")')
    local(spec['resource']).write_text('\n'.join(lines)+'\n')

for spec in specs:
    for s in spec['sources']:
        if not local(s['texture']).is_file(): raise FileNotFoundError(s['texture'])
        assert len({tuple(cell) for cell in s['cells']}) == len(s['cells'])
    emit(spec)
manifest={'tile_size':[16,16], 'tilesets':specs}
local(f'{ARCH}/tileset_manifest.json').write_text(json.dumps(manifest, indent=2)+'\n')
print('Generated', ', '.join(s['resource'] for s in specs))
