#!/usr/bin/env python3
"""Generate the optional, centered 25px Godot mouse-aim cursor."""
from pathlib import Path
from PIL import Image, ImageDraw

DEST = Path(__file__).resolve().parents[1] / 'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/ui/aim_cursor.png'

def build():
    image = Image.new('RGBA', (25, 25))
    draw = ImageDraw.Draw(image)
    dark, light, gold = '#193d3f', '#ffffff', '#ffe762'
    # Broken alternating-value arms and center do not form an outline.
    for first, last, color in [(3, 5, dark), (6, 8, light), (9, 10, gold)]:
        draw.rectangle((first, 11, last, 13), fill=color)
        draw.rectangle((24 - last, 11, 24 - first, 13), fill=color)
        draw.rectangle((11, first, 13, last), fill=color)
        draw.rectangle((11, 24 - last, 13, 24 - first), fill=color)
    for y, color in ((11, dark), (12, gold), (13, light)):
        draw.point((12, y), fill=color)
    return image

if __name__ == '__main__':
    DEST.parent.mkdir(parents=True, exist_ok=True)
    build().save(DEST)
    print(f'Wrote {DEST}')
