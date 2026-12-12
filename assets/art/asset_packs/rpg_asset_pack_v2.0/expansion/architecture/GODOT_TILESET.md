# Godot 4.3 TileSets

`ArchitectureTileSet.tres` and `../structures/StructuresTileSet.tres` provide the documented art cells as ready-to-select Godot `TileSetAtlasSource` entries. Set a TileMap layer's `tile_set` to either resource. Each tile is one 16 × 16 cell, with no padding, offset or alternative tiles. Cell coordinates are the atlas coordinates in the respective README. No physics, navigation, terrain rules, occlusion, interaction, or y-sorting is configured: set those according to the actual level and game logic.

Architecture source IDs:

| ID | Source | Cells |
| --- | --- | --- |
| 0 | `exterior.png` | 21 documented cells |
| 1 | `interior.png` | 13 documented cells |
| 2 | `furniture.png` | 10 documented cells |

The 32 × 32 bookshelf and 32 × 16 desk are individual cells, not single TileSet objects: place all their cells together as shown in the architecture README. Arrange bed top and bottom together. A TileMap paints the full 16px cell, including transparency, so place furniture on its own layer above the floor. Configure collision and y-sort based on the final object and room.

The [structures TileSet legend](../structures/GODOT_TILESET.md) lists its source IDs. Both resources are generated from one manifest at `architecture/tileset_manifest.json`. From the project root, run:

```sh
python3 scripts/build_modular_tilesets.py
godot --headless --path . --editor --import
godot --headless --path . --script res://scripts/check_modular_tilesets.gd
```

The first command deterministically recreates the two `.tres` files and manifest without changing the PNGs. The validator loads both resources in Godot, checks source IDs, counts, nonempty regions and 16 × 16 atlas rectangles, then places every tile into a TileMap and reads its source and atlas coordinate back. It also verifies that no collision or navigation layers are accidentally configured. Import the PNGs before running it. The example composition is a preview and intentionally has no TileSet source.
