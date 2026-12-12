# Structures TileSet source IDs

`StructuresTileSet.tres` contains 16 × 16 atlas cells, and is ready to assign to a Godot 4.3 TileMap. See the [architecture TileSet guide](../architecture/GODOT_TILESET.md) for generation and validation commands. These are visual cells without collision, navigation, terrain rules or scene interactions.

| Source ID | Texture | Cells |
| --- | --- | --- |
| 0, 1, 2 | `cliff_grass.png`, `cliff_grass_alt1.png`, `cliff_grass_alt2.png` | 3 × 3 each |
| 3, 4, 5 | `cliff_cave.png`, `cliff_cave_alt1.png`, `cliff_cave_alt2.png` | 3 × 3 each |
| 6, 7, 8 | `ruin_wall.png`, `ruin_wall_alt1.png`, `ruin_wall_alt2.png` | 3 × 3 each |
| 9 | `ruin_stairs.png` | 3 × 3 |
| 10 | `cave_entrance.png` | 3 × 3 |
| 11 | `ruin_gate.png` | 7 visible cells in a 3 × 3 layout |
| 12 | `ruin_columns.png` | 2 × 2 |
| 13 | `ruin_floor.png` | 4 × 1 |

Coordinates match the image grid and the assembly instructions in [README.md](README.md). The gate's fully transparent cells `(1,1)` and `(1,2)` are deliberately omitted; leave those positions unpainted so the background shows through. The fixed 3 × 3 stairs, cave and gate are sets of individual cells, not a one-click multi-cell tile: place the cells in their original arrangement on an appropriate layer. Each 16 × 32 column likewise needs its top and bottom cells together. Add the appropriate scene collision, route connections, occlusion and interaction separately.
