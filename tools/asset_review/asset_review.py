#!/usr/bin/env python3
"""Validate the 16px expansion and build an offline, interactive review gallery.

Requires Pillow. All outputs are written to paths supplied on the command line;
none of the source images are modified.
"""
from __future__ import annotations

import argparse
import base64
import json
import re
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_PACK = ROOT / 'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion'
PALETTE = {tuple(bytes.fromhex(s)) for s in (
    'e4a672', 'b86f50', '743f39', '3f2832', '9e2835', 'e53b44',
    'fb922b', 'ffe762', '63c64d', '327345', '193d3f', '4f6781',
    'afbfd2', 'ffffff', '2ce8f4', '0484d1')}

def documented_dimensions(relative_path: str):
    """Return the fixed size for the pack's intentionally non-16px sheets."""
    area_sizes = {
        'area_feedback/thunderbolt_windup.png': (804, 201),
        'area_feedback/dark_hole_pull.png': (235, 235),
        'area_feedback/dark_hole_core_range.png': (51, 51),
        'dark_hole_visual/arms.png': (1656, 207),
        'dark_hole_visual/core.png': (51, 51),
        'strike/bolt.png': (195, 105),
        'strike/impact.png': (102, 17),
        'strike/pulse_100.png': (1206, 201),
    }
    if relative_path in area_sizes:
        return area_sizes[relative_path]
    if relative_path == 'ui/aim_cursor.png':
        return (25, 25)  # one static mouse pointer with its hotspot at (12, 12)
    if relative_path == 'cards/card_template_60x84.png':
        return (120, 84)
    if relative_path.startswith('cards/') and relative_path.endswith('.png'):
        return (54, 58)
    if relative_path in ('characters/player_cast.png', 'characters/player_hit.png'):
        return (72, 72)  # four 18px padded frames in four direction rows
    if relative_path == 'characters/player_action_shadow.png':
        return (18, 18)  # separate shadow for the padded player cell
    if relative_path == 'interactive_states/playmat_focus.png':
        return (128, 21)  # four 32x21 overlay frames
    if relative_path in ('interactive_states/playmat_saved.png',
                         'interactive_states/playmat_shuffle.png'):
        return (160, 21)  # five 32x21 overlay frames
    return None

def default_frame_size(relative_path: str, width: int, height: int):
    """Pick a useful first slice; the gallery still permits manual changes."""
    area_cells = {
        'area_feedback/thunderbolt_windup.png': (201, 201),
        'area_feedback/dark_hole_pull.png': (235, 235),
        'area_feedback/dark_hole_core_range.png': (51, 51),
        'dark_hole_visual/arms.png': (207, 207),
        'dark_hole_visual/core.png': (51, 51),
        'strike/bolt.png': (65, 105),
        'strike/impact.png': (17, 17),
        'strike/pulse_100.png': (201, 201),
    }
    if relative_path in area_cells:
        return area_cells[relative_path]
    if relative_path == 'cards/card_template_60x84.png':
        return (60, 84)
    if relative_path.startswith('cards/'):
        return (54, 58)
    if relative_path in ('characters/player_cast.png', 'characters/player_hit.png',
                         'characters/player_action_shadow.png'):
        return (18, 18)
    if relative_path in ('interactive_states/playmat_focus.png',
                         'interactive_states/playmat_saved.png',
                         'interactive_states/playmat_shuffle.png'):
        return (32, 21)
    if relative_path.startswith('boss/'):
        return (80, 80)
    if relative_path == 'card_frames.png':
        return (32, 48)
    if relative_path == 'card_effects/dark_hole_core.png':
        return (32, 32)
    if relative_path.startswith('ui/panel_'):
        return (48, 48)
    if relative_path == 'architecture/composition_example.png':
        return (width, height)
    if width % 16 or height % 16:
        return (width, height)
    return (16, 16)

def import_metadata_issue(path: Path, pack: Path):
    """Check source binding when a Godot project root can be identified."""
    metadata = path.with_name(path.name + '.import')
    if not metadata.is_file():
        return None  # Missing files are reported separately.
    project = next((parent for parent in (pack.resolve(), *pack.resolve().parents)
                    if (parent / 'project.godot').is_file()), None)
    if project is None:
        return None  # A standalone image directory has no res:// root to compare.
    expected = path.resolve().relative_to(project).as_posix()
    match = re.search(r'^source_file="res://([^"]+)"\s*$', metadata.read_text(encoding='utf-8'), re.MULTILINE)
    if not match or match.group(1) != expected:
        return f'Godot import source does not match res://{expected}'
    return None


def discover(pack: Path):
    if not pack.is_dir():
        raise ValueError(f'Pack directory does not exist: {pack}')
    paths = sorted(pack.rglob('*.png'))
    if not paths:
        raise ValueError(f'No PNGs found in: {pack}')
    return paths


def inspect(path: Path, pack: Path):
    with Image.open(path) as source:
        source.load()
        image = source.convert('RGBA')
    pixels = image.get_flattened_data() if hasattr(image, 'get_flattened_data') else image.getdata()
    colors = set(pixels)
    opaque = {rgba[:3] for rgba in colors if rgba[3] == 255}
    alpha = {rgba[3] for rgba in colors}
    cell_width, cell_height = default_frame_size(path.relative_to(pack).as_posix(), image.width, image.height)
    return {
        'path': path.relative_to(pack).as_posix(),
        'width': image.width,
        'height': image.height,
        'cell_width': cell_width,
        'cell_height': cell_height,
        'colors': len(opaque),
        'transparent': 0 in alpha,
        'partial_alpha': sorted(alpha - {0, 255}),
        'off_palette': sorted('#%02x%02x%02x' % rgb for rgb in opaque - PALETTE),
        'empty': alpha == {0},
        'import_exists': path.with_name(path.name + '.import').is_file(),
        'import_issue': import_metadata_issue(path, pack),
    }


def validate(args):
    errors, warnings = 0, 0
    paths = discover(args.pack)
    for path in paths:
        try:
            item = inspect(path, args.pack)
        except (OSError, ValueError) as exc:
            print(f'ERROR {path}: cannot read image: {exc}')
            errors += 1
            continue
        issues = []
        if item['partial_alpha']:
            issues.append('partial alpha (antialiasing)')
        if item['off_palette']:
            issues.append('colors outside Endesga 16: ' + ', '.join(item['off_palette']))
        if item['empty']:
            issues.append('entire sheet is transparent')
        if item['import_issue']:
            issues.append(item['import_issue'])
        expected_size = documented_dimensions(item['path'])
        if expected_size and (item['width'], item['height']) != expected_size:
            issues.append(f'dimensions {item["width"]}x{item["height"]}; expected {expected_size[0]}x{expected_size[1]}')
        elif expected_size is None and (item['width'] % 16 or item['height'] % 16):
            print(f"WARN {item['path']}: dimensions {item['width']}x{item['height']} do not align to a 16-pixel grid; check intended layout")
            warnings += 1
        for issue in issues:
            print(f"ERROR {item['path']}: {issue}")
            errors += 1
        if not item['import_exists']:
            level = 'ERROR' if args.require_imports else 'WARN'
            print(f"{level} {item['path']}: missing Godot .png.import")
            if args.require_imports:
                errors += 1
            else:
                warnings += 1
    print(f'Checked {len(paths)} PNGs: {errors} errors, {warnings} warnings.')
    return 1 if errors else 0


def gallery(args):
    items = []
    for path in discover(args.pack):
        item = inspect(path, args.pack)
        item['data'] = 'data:image/png;base64,' + base64.b64encode(path.read_bytes()).decode('ascii')
        items.append(item)
    # Escape < so a filename cannot close the JSON script element.
    data = json.dumps(items, ensure_ascii=True).replace('<', '\\u003c')
    document = TEMPLATE.replace('__ASSETS_JSON__', data)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(document, encoding='utf-8')
    print(f'Wrote {len(items)} embedded PNGs to {args.output}')
    return 0


TEMPLATE = r'''<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>16-pixel asset review</title><style>
:root{color-scheme:dark;font:15px system-ui,sans-serif}body{margin:0;background:#20252b;color:#eee}header{padding:1rem 1.5rem;background:#303841}h1{font-size:1.3rem;margin:0 0 .35rem}p{line-height:1.45}main{display:grid;grid-template-columns:minmax(220px, 28%) 1fr;gap:1rem;padding:1rem}aside{max-height:82vh;overflow:auto}button,input,select{font:inherit}button,select,input{background:#313b46;border:1px solid #677789;color:#fff;border-radius:4px;padding:.35rem}button{cursor:pointer}button:hover,button:focus-visible{background:#50677b}#files{display:grid;gap:.25rem;margin-top:.75rem}#files button{text-align:left;overflow-wrap:anywhere}#files button[aria-current=true]{border-color:#ffe762}section{min-width:0}label{display:inline-flex;align-items:center;gap:.3rem;margin:.25rem .5rem .25rem 0}input[type=number]{width:4.5rem}input[type=search]{width:100%;box-sizing:border-box}canvas{image-rendering:pixelated;max-width:100%;height:auto}.canvasbox{overflow:auto;background:#536a58;padding:1rem;border-radius:4px}.preview{display:flex;align-items:start;gap:1rem;flex-wrap:wrap}#frame{max-width:none}.muted{color:#b8c3cd}#issues{color:#ffe762;overflow-wrap:anywhere}code{overflow-wrap:anywhere}button:disabled{opacity:.5;cursor:default}@media(max-width:700px){main{display:block}aside{max-height:16rem;margin-bottom:1rem}.canvasbox{padding:.5rem}}
</style></head><body><header><h1>16-pixel asset review</h1><p>Embedded offline copy of the sheets. Review at native scale, then on light and dark backgrounds; the controls never modify the source.</p></header>
<main><aside><label for="filter">Filter filenames</label><input id="filter" type="search" autocomplete="off"><div id="files"></div></aside><section><h2 id="name"></h2><p id="meta" class="muted"></p><p id="issues"></p>
<label>Background <select id="bg"><option value="#536a58">Grass</option><option value="#263841">Dark</option><option value="#e4a672">Sand</option><option value="#eeeeee">Light</option><option value="#777777">Gray</option></select></label>
<h3>Whole sheet</h3><p class="muted">Displayed at 4× with nearest-neighbor scaling. Scroll to inspect wide sheets.</p><div class="canvasbox" id="sheetbox"><canvas id="sheet"></canvas></div>
<h3>Frame inspector</h3><p class="muted">Set the cell dimensions and optional margin/spacing from the pack guide. Frames are numbered left to right, then top to bottom. Playback is a review aid, not necessarily the intended animation sequence.</p>
<div><label>Width <input type="number" id="fw" min="1" value="16"></label><label>Height <input type="number" id="fh" min="1" value="16"></label><label>Margin <input type="number" id="margin" min="0" value="0"></label><label>Spacing <input type="number" id="spacing" min="0" value="0"></label></div>
<div><label>Frame <input type="number" id="index" min="0" value="0"></label><label>Through <input type="number" id="end" min="0" value="0"></label><label>Frame time (ms) <input type="number" id="ms" min="20" value="150"></label><button id="play">Play</button></div>
<div class="preview"><div class="canvasbox" id="framebox"><canvas id="frame" width="16" height="16"></canvas></div><p id="frameinfo" class="muted"></p></div>
</section></main><script type="application/json" id="assets">__ASSETS_JSON__</script><script>
'use strict';
const assets=JSON.parse(document.getElementById('assets').textContent), el=id=>document.getElementById(id);
const list=el('files'), sheet=el('sheet'), frame=el('frame'); let current=0, image=new Image(), playing=false, timer=null, loadToken=0;
const number=id=>Math.max(0,Math.floor(Number(el(id).value)||0));
function geometry(){let w=Math.max(1,number('fw')), h=Math.max(1,number('fh')), m=number('margin'), s=number('spacing'); let cols=Math.max(0,Math.floor((image.width-2*m+s)/(w+s))),rows=Math.max(0,Math.floor((image.height-2*m+s)/(h+s)));return {w,h,m,s,cols,rows,total:cols*rows}}
function draw(){if(!image.complete||!image.naturalWidth)return; const g=geometry();let i=number('index'); el('index').max=Math.max(0,g.total-1);el('end').max=Math.max(0,g.total-1); i=Math.min(i,Math.max(0,g.total-1));el('index').value=i;frame.width=g.w;frame.height=g.h;let scale=Math.min(12,192/Math.max(g.w,g.h));frame.style.width=(g.w*scale)+'px';frame.style.height=(g.h*scale)+'px';let c=frame.getContext('2d');c.imageSmoothingEnabled=false;c.clearRect(0,0,g.w,g.h);if(g.total){let x=g.m+(i%g.cols)*(g.w+g.s),y=g.m+Math.floor(i/g.cols)*(g.h+g.s);c.drawImage(image,x,y,g.w,g.h,0,0,g.w,g.h);el('frameinfo').textContent=`Frame ${i} of ${g.total-1}; source (${x}, ${y}), ${g.w} × ${g.h} pixels.`}else el('frameinfo').textContent='No complete frame fits these dimensions.';}
function stop(){playing=false;clearInterval(timer);timer=null;el('play').textContent='Play'}
function select(i){stop(); current=i; const a=assets[i];let token=++loadToken;el('name').textContent=a.path;el('meta').textContent=`${a.width} × ${a.height} pixels · ${a.colors} opaque colors · ${a.transparent?'has transparency':'opaque'} · ${a.import_exists?'Godot import metadata present':'Godot import metadata missing'}`;el('issues').textContent=[a.off_palette.length?'Outside palette: '+a.off_palette.join(', '):'',a.partial_alpha.length?'Contains partial alpha':'',a.empty?'Sheet is empty':'',a.import_issue||''].filter(Boolean).join(' · ');el('fw').value=a.cell_width;el('fh').value=a.cell_height;el('margin').value=0;el('spacing').value=0;el('index').value=0;const next=new Image();next.onload=()=>{if(token!==loadToken)return;image=next;sheet.width=image.width;sheet.height=image.height;sheet.style.width=(image.width*4)+'px';sheet.style.maxWidth='none';sheet.style.height=(image.height*4)+'px';let c=sheet.getContext('2d');c.imageSmoothingEnabled=false;c.clearRect(0,0,image.width,image.height);c.drawImage(image,0,0);const g=geometry();el('end').value=Math.max(0,g.cols-1);draw()};next.src=a.data;renderList()}
function renderList(){const q=el('filter').value.toLowerCase();list.replaceChildren();assets.forEach((a,i)=>{if(!a.path.toLowerCase().includes(q))return;let b=document.createElement('button');b.type='button';b.textContent=a.path;b.setAttribute('aria-current',String(i===current));b.onclick=()=>select(i);list.appendChild(b)})}
for(const id of ['fw','fh','margin','spacing','index','end'])el(id).addEventListener('input',()=>{stop();draw()});el('filter').addEventListener('input',renderList);el('bg').addEventListener('change',()=>{el('sheetbox').style.background=el('bg').value;el('framebox').style.background=el('bg').value});el('play').onclick=()=>{if(playing){stop();return}const g=geometry();if(!g.total)return;let start=number('index'),end=Math.min(number('end'),g.total-1);if(end<start)end=start;playing=true;el('play').textContent='Stop';timer=setInterval(()=>{let i=number('index');el('index').value=i>=end?start:i+1;draw()},Math.max(20,number('ms')))};select(0);
</script></body></html>'''


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--pack', type=Path, default=DEFAULT_PACK,
                        help='directory to scan (default: RPG expansion)')
    sub = parser.add_subparsers(dest='command', required=True)
    p = sub.add_parser('validate', help='check palette, alpha, dimensions and import metadata')
    p.add_argument('--require-imports', action='store_true', help='treat missing import metadata as errors')
    p.set_defaults(run=validate)
    p = sub.add_parser('gallery', help='create a self-contained interactive HTML gallery')
    p.add_argument('output', type=Path, help='output HTML path; do not put generated files in the repository')
    p.set_defaults(run=gallery)
    args = parser.parse_args()
    try:
        return args.run(args)
    except (OSError, ValueError) as exc:
        print(f'ERROR: {exc}', file=sys.stderr)
        return 1


if __name__ == '__main__':
    raise SystemExit(main())
