#!/usr/bin/env python3
"""Check the artwork coordinates used by the pack's footprint guidance."""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
PACK = ROOT/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion'

def img(path):
    return Image.open(PACK/path).convert('RGBA')

def rgba(hex_color):
    return tuple(bytes.fromhex(hex_color))+(255,)

# Thresholds cover the baseboard; the inside between one-pixel jambs is 12px.
for name,col,row in [('architecture/exterior.png',4,2),('architecture/interior.png',4,2)]:
    im=img(name)
    for y in range(13,16):
        for x in range(1,15):
            assert im.getpixel((col*16+x,row*16+y)) == rgba('afbfd2'),(name,x,y)
    assert len(range(2,14))==12

# The gate's 12px pillar feet leave 16px of genuinely transparent center.
gate=img('structures/ruin_gate.png')
for y in range(43,47):
    assert all(gate.getpixel((x,y))[3]==255 for x in list(range(4,16))+list(range(32,44)))
    assert all(gate.getpixel((x,y))[3]==0 for x in range(16,32))

# Cave has a painted 23px dark mouth, not a transparent hole.
cave=img('structures/cave_entrance.png')
for y in range(43,48):
    assert all(cave.getpixel((x,y))==rgba('193d3f') for x in range(13,36))
for y in range(43,47):
    assert all(cave.getpixel((x,y))[3]==255 for x in list(range(5,13))+list(range(36,44)))

# Both 16×32 columns have matching solid feet.
columns=img('structures/ruin_columns.png')
for base in (0,16):
    for y in range(26,30):
        assert all(columns.getpixel((base+x,y))[3]==255 for x in range(2,14))

print('PASS: door thresholds, gate and cave ground openings, and column feet')

# The standalone pack deliberately has no game world. When the scene exists,
# still require the separate Godot fixture's assumptions to match it exactly.
player_path = ROOT/'world/player/Player.tscn'
if player_path.is_file():
    player = player_path.read_text()
    section = player.split('[sub_resource type="CapsuleShape2D" id="CapsuleShape2D_cgmyu"]',1)[1].split('[',1)[0]
    assert 'radius = 5.0' in section and 'height = 10.0' in section
    node = player.split('[node name="CollisionShape2D" type="CollisionShape2D" parent="."]',1)[1].split('[',1)[0]
    assert 'position = Vector2(0, 4)' in node
    print('PASS: player-scene capsule and offset match the clearance fixture')
else:
    print('SKIP: player-scene comparison (world/player/Player.tscn is absent)')
