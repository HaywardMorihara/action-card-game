#!/usr/bin/env python3
"""Check deterministic strike images and binary Endesga pixels."""
from pathlib import Path
from PIL import Image
from build_strike_art import generate

root = Path(__file__).resolve().parents[1]
dest = root / 'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/strike'
for name, expected in generate().items():
    path = dest / name
    with Image.open(path) as source:
        actual = source.convert('RGBA')
    assert actual.size == expected.size and actual.tobytes() == expected.tobytes(), name
    assert {color for _, color in actual.getcolors(256)} <= {(0,0,0,0),(25,61,63,255),(4,132,209,255),(44,232,244,255),(255,255,255,255)}, name
    if name == 'impact.png':
        assert actual.crop((85, 0, 102, 17)).getbbox() is None, 'final impact frame must be transparent'
    assert path.with_suffix('.png.import').is_file(), name
    print('PASS', name, actual.size, 'binary alpha, palette, reproducible, imported')
