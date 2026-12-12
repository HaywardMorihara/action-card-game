#!/usr/bin/env python3
"""Compare literal game texture references with packed PNG pixels, read-only."""
from __future__ import annotations
import argparse
import hashlib
import json
import re
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
PACK = Path('assets/art/asset_packs/rpg_asset_pack_v2.0')
TEXTURE = re.compile(r'res://([^"\s]+?\.(?:png|webp|jpg))', re.IGNORECASE)
CARDS = ('banish', 'belladonna', 'berzerker', 'dark_hole', 'dragons_blood',
         'fast_feet', 'injection', 'mandrake_root', 'potion', 'quick_bandage',
         'regroup', 'thunderbolt')
ADAPTATIONS = {
    **{f'card_game/cards/prototype/{name}.png': (f'expansion/cards/{name}.png',
       'Alternate 54x58 illustration; not pixel-identical.') for name in CARDS},
    'card_game/cards/fireball/fireball_card.png': ('expansion/cards/fireball.png', 'Alternate 54x58 illustration; not pixel-identical.'),
    'card_game/cards/lightning_bolt/lightning_bolt_card.png': ('expansion/cards/lightning_bolt.png', 'Alternate 54x58 illustration; not pixel-identical.'),
    'ui/aimer.png': ('expansion/ui/aim_cursor.png', 'Optional 25x25 alternative, centered hotspot (12,12); not pixel-identical to the game cursor.'),
    'world/areas/prototype/RuinsBarriers.png': ('expansion/terrain_supplements/ruins_barriers_tileset.tres', 'Optional authored TileSet preserves the first 12 atlas coordinates and collision layer.'),
    'world/objects/outdoor/pumpkin.png': ('expansion/interactive_states/jack_o_lantern_flicker.png', 'Original pack has first two game frames; separate four-frame flicker requires scene animation changes.'),
    'world/decoratives/christmas/snowflake.png': ('expansion/ambient/snow_particle_16.png', 'Authored 16x16 particle; centered fleck rotates differently from original, so review in the target scene.'),
}


def pixels(path: Path):
    with Image.open(path) as image:
        image = image.convert('RGBA')
        return image.size, hashlib.sha256(image.tobytes()).digest()


def inventory(root: Path):
    pack = root / PACK
    indices = {}
    for image in sorted(pack.rglob('*.png')):
        indices.setdefault(pixels(image), []).append(image.relative_to(root).as_posix())
    refs = {}
    for name in ('world', 'card_game', 'ui'):
        for source in sorted((root / name).rglob('*')):
            if source.suffix not in ('.tscn', '.tres', '.gd') or not source.is_file():
                continue
            for match in TEXTURE.findall(source.read_text(encoding='utf-8')):
                refs.setdefault(match, set()).add(source.relative_to(root).as_posix())
    rows = []
    for source, consumers in sorted(refs.items()):
        image = root / source
        row = {'texture': source, 'consumers': sorted(consumers)}
        if '%' in source or '{' in source or '}' in source or '$' in source:
            # A template is not evidence of any particular runtime texture.
            row.update(status='dynamic', dimensions=None, exact_matches=[])
        elif not image.is_file():
            row.update(status='missing_source', dimensions=None, exact_matches=[])
        else:
            dims, digest = pixels(image)
            matches = indices.get((dims, digest), [])
            row.update(dimensions=list(dims), exact_matches=matches)
            if matches:
                row['status'] = 'exact'
            elif source in ADAPTATIONS:
                target, note = ADAPTATIONS[source]
                row.update(status='adaptation' if (pack / target).is_file() else 'missing_adaptation',
                           alternative=(PACK / target).as_posix(), note=note)
            else:
                row['status'] = 'unresolved'
        rows.append(row)
    return rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--json', action='store_true', help='Output machine-readable rows')
    parser.add_argument('--check', action='store_true', help='Fail for missing or unresolved literal textures')
    args = parser.parse_args()
    if not (ROOT / 'world').is_dir():
        print('SKIP: texture inventory requires the game checkout')
        return 0
    missing = [name for name in ('card_game', 'ui') if not (ROOT / name).is_dir()]
    if missing:
        parser.exit(1, f"Game world exists but required source directories are missing: {', '.join(missing)}\n")
    rows = inventory(ROOT)
    if args.json:
        print(json.dumps(rows, indent=2))
    else:
        for row in rows:
            print(f"{row['status'].upper()}: {row['texture']} {row['dimensions']}")
            for consumer in row['consumers']:
                print(f'  used literally by {consumer}')
            for match in row['exact_matches']:
                print(f'  exact RGBA match: {match}')
            if row.get('alternative'):
                print(f"  documented alternative: {row['alternative']} — {row['note']}")
        print(f'{len(rows)} literal texture paths; dynamic paths and scene reachability are not inferred.')
    return int(args.check and any(row['status'] in ('unresolved', 'missing_source', 'missing_adaptation') for row in rows))


if __name__ == '__main__':
    raise SystemExit(main())
