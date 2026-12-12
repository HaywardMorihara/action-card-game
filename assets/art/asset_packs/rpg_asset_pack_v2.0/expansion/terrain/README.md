# 16 × 16 terrain transitions

Twelve opaque 47-tile 8-neighbor atlases, plus matching four-variant ground rows, use the Endesga 16 palette. Each atlas is 128 × 384 pixels: 8 columns by 24 rows, with four 8 × 6 blocks of 16 × 16 cells. Each block contains the same 47 masks with a different texture variation. The eighth cell of each block’s final row (column 7, rows 5, 11, 17, 23) is transparent and unused. The file name is **foreground_background**: for `grass_earth.png`, grass is the connected terrain and earth is its surrounding material.

| Atlas | Foreground | Surrounding material | Typical use |
| --- | --- | --- | --- |
| `grass_earth.png` | grass | earth | garden and path edges |
| `autumn_earth.png` | autumn ground | earth | seasonal path edges |
| `snow_earth.png` | snow | earth | thawed paths and snowbanks |
| `grass_stone.png` | grass | stone | overgrown plazas and ruins |
| `cave_stone.png` | dark cave floor | stone | cave recesses |
| `water_sand.png` | water | sand | ponds and shores |
| `water_stone.png` | water | stone | channels and pools |
| `forest_earth.png` | deep green | earth | forest or jungle clearings |
| `marsh_water.png` | deep green | dark marsh water | marsh islands; layer `../ambient/marsh_reeds.png` for reeds |
| `water_grass.png` | water | grass | riverbanks and ponds |
| `snow_stone.png` | snow | stone | mountain snow and ruins |
| `lava_cave.png` | lava | dark cave | volcanic pools |

The separate `*_ground.png` strips have four 16 × 16 cells per material. For every ground strip except lava, two cells intentionally repeat the same plain surface so a uniform random choice favors quieter areas; the other two contain different sparse marks. Lava uses four textured cells. They are opaque; use a background ground tile below or beside the transition atlas. For a water pool, place `water_sand` tiles for the water cells and fill other cells with `sand_ground`. The full foreground cell (mask 255) can be interspersed with the four water ground variants. Transition atlases are static; water has no animated waves or transparency, and collision remains the responsibility of the level.

## Map eight neighbors to the atlas

The mask describes neighboring **foreground** cells, clockwise from north: N=1, NE=2, E=4, SE=8, S=16, SW=32, W=64, NW=128. The center is assumed to be foreground. Ignore each diagonal unless both adjacent cardinal neighbors are present: for example, keep NE only when N and E are set. This normalizes 256 combinations to the 47 atlas entries. `atlas.json` maps each normalized mask, as a string, to zero-based `[column, row]` in the first block. Add 6, 12, or 18 to the row for the other three variants. It also records the dimensions and bit order.

## Godot TileSets

Each `*_tileset.tres` pairs the named transition atlas with its matching surrounding ground. Assign it to a Godot 4.3 `TileMapLayer`: **source ID 0** is the 188-cell transition atlas, and **source ID 1** contains the four surrounding-ground variants at `(0, 0)` through `(3, 0)`. The four empty atlas cells are not configured. These resources deliberately have no collision, navigation, or Godot terrain peering bits; set those up for the level's actual gameplay.

`TerrainAutotile.gd` supplies `neighbor_mask(cells, position)`, `normalize(raw_mask)`, and `atlas_coords(raw_mask, variant)` (variant 0–3, default 0). `cells` is a `Dictionary` keyed by `Vector2i` for every occupied foreground cell. For example, after assigning `grass_earth_tileset.tres` to `$TileMapLayer`, fill a region using source 0 for the foreground and source 1 for everything surrounding it:

```gdscript
const Terrain = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain/TerrainAutotile.gd")
# cells contains foreground positions; region contains all positions to draw.
for cell: Vector2i in region:
    var variant: int = posmod(hash(cell), 4)
    if cells.has(cell):
        var atlas_pos: Vector2i = Terrain.atlas_coords(Terrain.neighbor_mask(cells, cell), variant)
        $TileMapLayer.set_cell(cell, 0, atlas_pos)
    else:
        $TileMapLayer.set_cell(cell, 1, Vector2i(variant, 0))
```

Keep `cells` as the source of truth; when editing the map, recalculate the changed cell and its eight neighbors. Never pass background cells to the transition lookup. To regenerate the twelve resource files after changing `atlas.json`, run `python3 assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain/generate_tilesets.py`. Import the project in Godot 4.3, then run `godot --headless --path . --script res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain/test_tilesets.gd` to check source IDs, tile counts, mask coverage, and a `TileMapLayer` cell round-trip.

Rebuild with `python3 scripts/build_terrain_expansion.py` (requires Pillow). The builder exhaustively checks all 4,096 local occupancy patterns for matching foreground/background material along adjacent horizontal edges; the geometry is rotationally symmetric, so this also covers vertical edges. Run `python3 scripts/check_terrain_art.py` to check the actual atlas boundary colors, all masks, variants, and unused cells. Run `python3 scripts/check_terrain_joins.py` to check actual color joins for every valid neighboring mask pair in both orientations, all variant combinations, background and foreground strips, normalized inner corners, rotation, reflection, and palette. These checks do not cover gameplay collision or aesthetic composition. Review the tiles with characters and props at gameplay zoom before integrating them into a level.
