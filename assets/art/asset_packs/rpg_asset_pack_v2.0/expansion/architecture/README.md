# Modular village and interior architecture

These 16 × 16 grid pieces are source art for the original 16-pixel direction. They do not modify any of the current game's scenes or the 32-pixel Mosswood milestone. PNGs use Endesga 16 and full transparency for empty pixels; draw with nearest-neighbor filtering at integer scale. Coordinates below are **column, row**, zero-based. Empty cells are transparent. The sheets have no padding between cells.

The included [Godot TileSet](GODOT_TILESET.md) exposes these cells with documented source IDs. See [assembly and collision starting points](ASSEMBLY_AND_COLLISION.md) for doorway clearance, sort origins and suggested grounded footprints.

## Exterior (`exterior.png`, 9 × 3 cells)

| Cells | Description |
| --- | --- |
| `(0,0) (1,0) (2,0)` | Roof top: left, repeat, right. |
| `(3,0) (4,0) (5,0)` | Roof middle: left, repeat, right. |
| `(6,0) (7,0) (8,0)` | Eave: left, repeat, right. |
| `(0,1) (1,1) (2,1)` | Upper red wall: left post, repeat, right post. |
| `(0,2) (1,2) (2,2)` | Ground-floor wall and foundation: left post, repeat, right post. |
| `(3,1)` / `(3,2)` | Arched window top / bottom. |
| `(4,1)` / `(4,2)` | Closed door top / threshold. |
| `(5,1)` / `(5,2)` | Hanging sign wall / plain wall with foundation. |

For a building at least three cells wide, place a left, as many repeats as needed, and a right tile for each of the three roof rows and the two facade rows. Window, door and sign tiles replace **middle** wall cells. The window and door use both facade rows at the same column. The threshold occupies the bottom 3 pixels of the lower door cell. Place ground/path tiles beneath the building; the pieces do not define collisions, occlusion or an enterable doorway.

## Interior (`interior.png`, 9 × 3 cells)

| Cells | Description |
| --- | --- |
| `(0,0) (1,0) (2,0)` | Upper back wall: left, repeat, right. |
| `(0,2) (1,2) (2,2)` | Lower back wall with baseboard: left, repeat, right. |
| `(3,0)` / `(3,2)` | Window top / bottom wall cells. |
| `(4,0)` / `(4,2)` | Closed door top / bottom wall cells. |
| `(0,1)` / `(1,1)` | Two wooden floor variants. |
| `(2,1)` | Stone floor. |

Build a two-cell-tall back wall, pairing the upper cells above their corresponding lower cells. Repeat the middle wall horizontally and substitute paired window/door cells where wanted. Lay floor variants below; horizontal plank seams continue across cell boundaries. The sample alternates wood variants to break repetition. These are top-down room pieces, not an automatic wall or terrain set: place walls and collision polygons deliberately.

## Furniture (`furniture.png`, 9 × 2 cells)

| Cells | Description |
| --- | --- |
| `(0,0)`–`(1,1)` | 32 × 32 bookshelf, four cells in their 2 × 2 arrangement. |
| `(2,0)`–`(3,0)` | 32 × 16 library desk, two adjacent cells. |
| `(4,0)` | 16 × 16 chair. |
| `(5,0)` / `(5,1)` | 16 × 32 bed, top and bottom. |
| `(6,0)` | 16 × 16 table lamp. |

Furniture cells contain transparency and are intended on a layer above the floor. Keep multi-cell objects together and set sort origin, collision and interactions in the game. The bed and shelf occupy multiple cells but need not block every pixel of their visual bounds.

`composition_example.png` is a non-playable 18 × 7-cell illustration assembled from these sheets, showing a 7-cell exterior and a room, with the original player sprite for scale (its translucent shadow is omitted in the sample). It is a layout reference, not an atlas. The roof, walls and flooring may be stretched by repeating the specified cells; the shelf, desk and bed must stay in their listed arrangements.

Regenerate all four images using `python3 scripts/build_architecture.py` (Pillow required). The script contains the editable pixel shapes. Run `python3 scripts/check_architecture.py` to verify the documented joins, dimensions and palette. Test scenes at actual gameplay zoom with the player and UI, add collision/occlusion and interactables, and check lighting and visual contrast against the chosen biome before production use.
