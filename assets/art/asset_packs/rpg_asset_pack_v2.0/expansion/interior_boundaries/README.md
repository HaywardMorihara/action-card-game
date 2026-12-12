# Interior room boundaries

These 15 authored 16 × 16 cells complete the back-wall-and-floor kit in `../architecture/interior.png` with matching side walls, south-wall rails and a two-cell exit. They are a separate visual alternative: the original pack and all game scenes are unchanged. `interior_boundaries.png` is a 128 × 32 atlas, eight columns by two rows, with Endesga 16 colors and transparent empty pixels. Cell `(7,1)` is unused. Draw with nearest-neighbor filtering at integer scale.

| Cell | Use |
| --- | --- |
| `(0,0)`, `(1,0)` | Left connection below the existing back-wall left baseboard; repeatable left side. |
| `(2,0)` | Left side to south rail, upper row. |
| `(3,0)`, `(4,0)` | Right connection and repeatable right side. |
| `(5,0)` | Right side to south rail, upper row. |
| `(6,0)` | Repeatable south rail, upper row. |
| `(7,0)`, `(0,1)` | Left and right halves of the upper exit. |
| `(1,1)` | Repeatable south rail, lower row. |
| `(2,1)`, `(3,1)` | Left and right halves of the lower exit. |
| `(4,1)`, `(5,1)` | Lower left and right south corners. |
| `(6,1)` | Plain blue middle back wall, for extending the wall vertically. |

## Assembly and collision

Place the existing interior upper and lower back-wall cells in the top and bottom of a back wall. For a three-cell-high back wall, put the left/right repeat cells at its sides and `(6,1)` across its middle. The left and right connection cells start directly below the existing back-wall baseboard; repeat the side cells to reach the south corners. Use `(2,0)` and `(5,0)` for the upper south corners, fill between them with `(6,0)`, and replace two neighboring cells with the upper exit halves in order. Directly below, use `(4,1)`, `(1,1)` and `(5,1)`, substituting the two lower exit halves under the upper halves. Leave the transparent pixels below the threshold open to the scene behind. The provided [visual TileSet](InteriorBoundariesTileSet.tres) exposes source ID 0 and all 15 cells; it has **no collision, navigation or terrain rules**.

The warm threshold is 26 pixels wide at the rail. The current player's capsule is 10 pixels wide, but transparent art does not remove an underlying tile or collider. Add level-specific wall shapes and a real door/transition area. The current Home uses collision on its existing south-wall tiles; its exit trigger requests the village transition **before the character traverses those colliders**. The real-scene check below retains those original colliders; it verifies the trigger, not physical traversal through an open wall. Do not interpret the visual gap as permission to walk through without changing the level's physics. The narrow side faces align with the inner four-pixel edge of the current Home side-wall collision; check your own collision, y-sort, camera and touch controls.

`HomeVisualFixture.gd` is a test-only composition helper for the current Home scene. It hides the original wall visuals, retains their collision and the original floor, and adds non-colliding back-wall and boundary layers. It modifies an instance in memory, not the `.tscn`; it is not an automatic integration into the game.

## Rebuild and verify

From the repository root, run `python3 scripts/build_interior_boundaries.py` (requires Pillow), then `python3 scripts/check_interior_boundaries.py` for the palette, documented joins to the existing kit, unused cell and visual exit width. Import in Godot 4.3 and run:

```sh
godot --headless --path . --script res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/interior_boundaries/test_tileset.gd
godot --headless --path . --script res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/interior_boundaries/test_home_layout.gd
```

The first test checks the visual TileSet, coordinate round-trips and absence of implicit collision/navigation. The second uses a temporary instance of the current Home: it checks the original side-wall collision against the real player and moves the player into the existing village-exit trigger. It prints `SKIP` when the game scene is absent from a standalone pack; a present but invalid scene fails. A separate isolated Web playtest confirmed the transition completes into Mosswood Village. These tests are starting points, not a substitute for checking art and movement after integrating the kit into a level.
