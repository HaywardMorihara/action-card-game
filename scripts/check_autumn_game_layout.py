#!/usr/bin/env python3
"""Verify mapped source cells and, when available, current game pixels."""
from PIL import Image
from build_autumn_game_layout import CELL, SOURCE_CELLS, ROOT, OUTPUT, load_source, repack

current = ROOT / 'world/areas/tiles/outdoor-autumn-grass-and-pathway.png'
source = load_source()
with Image.open(OUTPUT) as opened:
    built = opened.convert('RGBA')
assert built.size == (128, 128), 'Unexpected generated atlas dimensions'
assert built.tobytes() == repack().tobytes(), 'Built atlas differs from explicit mapping'
source_cells = [source.crop((i * CELL, 0, (i + 1) * CELL, CELL)).tobytes() for i in range(source.width // CELL)]
nonempty = 0
for y, row in enumerate(SOURCE_CELLS):
    for x, source_index in enumerate(row):
        cell = built.crop((x*CELL, y*CELL, (x+1)*CELL, (y+1)*CELL))
        assert cell.tobytes() == source_cells[source_index], f'Incorrect source at ({x},{y})'
        if cell.getchannel('A').getbbox():
            nonempty += 1
            assert cell.tobytes() in source_cells, f'Non-source cell at ({x},{y})'
assert nonempty == 58, f'Expected 58 nonempty cells, found {nonempty}'
print(f'Verified all 64 atlas cells ({nonempty} nonempty) match their supplied source and explicit mapping')
if current.exists():
    with Image.open(current) as opened:
        game = opened.convert('RGBA')
    assert game.size == (128, 128), 'Unexpected current game atlas dimensions'
    assert built.tobytes() == game.tobytes(), 'Built atlas differs from the current game pixels'
    print('Verified decoded pixels match the current game atlas')
else:
    print('SKIP: current game atlas is absent; game parity was not checked')
