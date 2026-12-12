# Assembly, layering and collision starting points

These are suggested **ground-contact** footprints for composing scenes, not collision already present in the visual TileSets. Coordinates use the top-left of each complete sprite or composed cell as `(0, 0)`, with `x` to the right and `y` down. Rectangles below are `[x, y, width, height]` with an exclusive right/bottom edge. Convert them to the origin and scale of the actual scene before creating shapes. Never infer collision from visible or transparent pixels alone: doors, stairs, cave transitions and elevation require gameplay logic.

The current `Player.tscn` collision is a capsule with radius 5, height 10 and its center offset 4 pixels downward. These examples assume that shape and unscaled pixel units. The [clearance checks](#checks) exercise a centered capsule through idealized openings; they do not test the actual maps or interaction areas. Door visuals here are **closed** and should only allow travel when the game opens or transitions them.

| Art and coordinate system | Suggested contact area or opening | Notes |
| --- | --- | --- |
| Exterior and interior door cells, lower 16 × 16 cell | Inner span `[2,14)` is 12px wide; threshold extends `[1,15)` horizontally. | The centered 10px capsule has 1px margin on each side in an ideal opening. This is deliberately tight. The art is closed; use a larger or differently shaped entrance if the game needs easier diagonal movement. Remove or split the surrounding wall collider while an entrance is passable. |
| `ruin_gate.png`, 48 × 48 | Feet `[4,43,12,4]` and `[32,43,12,4]`; clear center `[16,32)` is 16px wide at the feet. | Place separate foot colliders. The center cells `(1,1)` and `(1,2)` are transparent and omitted from the TileSet: leave the underlying passage walkable. |
| `cave_entrance.png`, 48 × 48 | Side contacts `[5,43,8,4]` and `[36,43,8,4]`; painted mouth `[13,36)` is 23px wide at the threshold. | The mouth is dark **opaque artwork**, not transparency. It hides the background visually but does not remove a cliff or collider beneath it. Leave a gap in the cliff collision and add the intended transition/occlusion separately. |
| Either column in `ruin_columns.png`, local 16 × 32 region | Foot `[2,26,12,4]`. | Anchor at the ground contact; arrange both atlas cells as one object. |
| Bookshelf, local 32 × 32 region | Start with `[1,26,30,5]` if mounted on the back wall. | Keep the wall and any needed side collision separately. If the shelf is freestanding, add depth suited to movement around it. |
| Desk, local 32 × 16 region | Start with `[1,10,30,6]`. | This covers the tabletop's front and both legs, including the clear space between legs. Make a separate interaction area. |
| Chair, local 16 × 16 region | Start with `[2,8,12,7]`. | Adjust if the player should approach or sit closer. |
| Bed, local 16 × 32 region | Start with `[2,12,12,19]` for a freestanding bed. | Narrower ground-contact collision may be appropriate against a wall. |
| Table lamp | Usually no separate world collider. | Treat it as desk decoration unless gameplay gives it a physical interaction. |

Cliffs and ruin walls need a level-specific blocking edge along their ground-contact line. Break the edge at actual stairs, gates and cave entrances; the visual atlas cannot know where exits or elevation changes belong. The stair treads span `[4,44)` (40px) between their side masses. A stair is a visual transition only; connect its upper and lower routes in the level.

## Layers and sorting

Paint terrain and floors on a background layer. Place opaque cliff/wall faces above their backgrounds, and place cave, stair or gate art on a separate layer or scene so each can be adjusted independently. Cut the route in the underlying wall/cliff and collision before adding an entrance: a transparent gate center reveals whatever is behind it, and an opaque cave mouth merely covers it visually. A tile that is empty in an upper layer does not erase tiles in a lower layer.

For a tall prop or multi-cell structure that the player can walk around, group its art under a scene or node with its sort origin at the contact point. Painting individual atlas cells with independent y-sorting can make halves of a shelf, bed or gate sort on opposite sides of a character. If the intended camera needs the actor to pass behind an arch or roof, split its foreground overhang from its back/ground part and test both approaches; a single all-front or all-back layer cannot represent every overlap. Give the desk, bed and shelf their own grounded collision and interaction areas rather than assigning identical collision to every visual tile.

## Checks

From the repository root, after Godot 4.3 imports the assets:

```sh
python3 scripts/check_pack_footprints.py
godot --headless --path . --script res://scripts/check_pack_clearance.gd
godot --headless --path . --script res://scripts/check_modular_tilesets.gd
```

The pixel check verifies threshold widths and the gate/cave/column contact coordinates. In the full game checkout it also requires the fixture's capsule assumptions to match `world/player/Player.tscn`. The standalone ZIP intentionally omits that scene, so the check reports `SKIP` for the player-scene comparison while still checking the artwork; verify the capsule against your game before using the fixture. The standalone Godot physics fixture tests a centered 10px capsule through 12px, 16px and 23px openings and confirms an off-center collision hits the side. The TileSet check verifies visual atlas regions and coordinate round trips. None of these creates collision in the pack or verifies a real level: exercise actual transitions, y-sort, camera, save states and movement in the final scene.
