#!/usr/bin/env python3
"""Check optional cursor pixels and its authored hotspot."""
from pathlib import Path
from PIL import Image
from build_aim_cursor import build

root = Path(__file__).resolve().parents[1]
path = root / 'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/ui/aim_cursor.png'
with Image.open(path) as source:
    image = source.convert('RGBA')
assert image.size == (25, 25)
assert image.tobytes() == build().tobytes(), 'Generated cursor differs from its editable source'
assert {color for _, color in image.getcolors(256)} <= {(0, 0, 0, 0), (25, 61, 63, 255), (255, 255, 255, 255), (255, 231, 98, 255)}
assert image.getpixel((12, 12)) == (255, 231, 98, 255)
for x, y in ((0, 0), (24, 0), (0, 24), (24, 24)):
    assert image.getpixel((x, y))[3] == 0
assert (path.with_suffix('.png.import')).is_file(), 'Godot import metadata missing'
print('PASS: 25x25 cursor matches deterministic source, uses binary alpha and Endesga colors, and marks (12,12)')
