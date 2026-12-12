#!/usr/bin/env python3
"""Repack the supplied CC0 59-cell autumn strip into its game atlas layout."""
from pathlib import Path
from hashlib import sha256
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
PACK = ROOT / 'assets/art/asset_packs/rpg_asset_pack_v2.0'
SOURCE = PACK / 'areas/tiles/outdoor-autumn-grass-and-pathway.png'
OUTPUT = PACK / 'game_layouts/autumn_grass_and_pathway.png'
SOURCE_SHA256 = 'c6e0788edaae0d5d34b63865c61beb5c5256c975254ba6d2869f7cd09b5210de'
CELL = 16
# Destination rows y=0..7, columns x=0..7. Each integer is the source
# strip's zero-based 16x16 cell index. Source cell 0 is fully transparent.
SOURCE_CELLS = (
    (0, 1, 2, 3, 4, 5, 6, 7),
    (8, 9, 10, 11, 12, 13, 14, 15),
    (16, 17, 18, 19, 20, 21, 22, 23),
    (24, 25, 26, 27, 28, 29, 30, 31),
    (32, 33, 34, 35, 36, 37, 38, 39),
    (40, 41, 42, 43, 44, 45, 46, 47),
    (48, 49, 50, 51, 52, 53, 54, 55),
    (56, 57, 58, 0, 0, 0, 0, 0),
)

def load_source():
    if sha256(SOURCE.read_bytes()).hexdigest() != SOURCE_SHA256:
        raise ValueError('Supplied source strip has changed; verify provenance before repacking.')
    source = Image.open(SOURCE).convert('RGBA')
    if source.size != (59 * CELL, CELL):
        raise ValueError(f'Unexpected source dimensions {source.size}')
    return source

def repack():
    source = load_source()
    output = Image.new('RGBA', (8 * CELL, 8 * CELL), (0, 0, 0, 0))
    for y, row in enumerate(SOURCE_CELLS):
        for x, index in enumerate(row):
            output.paste(source.crop((index * CELL, 0, (index + 1) * CELL, CELL)),
                         (x * CELL, y * CELL))
    return output

if __name__ == '__main__':
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    repack().save(OUTPUT)
    print(f'Wrote {OUTPUT.relative_to(ROOT)}')
