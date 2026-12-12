# Grassland Ruins barrier alternative

`ruins_barriers.png` is a newly drawn Endesga 16, opaque 384 × 16 strip of twenty-four 16 × 16 cells. It was authored by `scripts/build_prototype_barriers.py` from the palette and simple shapes; no pixels were copied from the prototype image. It targets the actual `Walls` layer in the existing Grassland Ruins area, whose prototype `RuinsBarriers.tres` uses source ID 0 and atlas columns 0–11. It is an **optional alternative**: none of the live game scenes are changed by adding it.

| Atlas column | Meaning |
| --- | --- |
| 0 | Plain water interior. |
| 1, 2, 3 | Water with a north, south or west shore respectively. |
| 4 | Timber barrier with small grassy/moss accents. |
| 5–7 | Alternate timber barrier cells. |
| 8–9 | Connected hedge variants, suited to a grass boundary. |
| 10–11 | Connected hedge variants with warm leaf accents; these replace the prototype's visually ground-like but blocked cells with a clearer obstacle. |
| 12 | East shore. |
| 13–16 | North-west, north-east, south-west and south-east shore corners. |
| 17–19 | Alternate water interiors with small ripples. |
| 20–23 | Alternate north, east, south and west shore cells with differently placed sand clumps. |

The first 12 atlas coordinates preserve the original layer's category positions. The optional east shore, corners and ripple cells require placement or code; existing scene data does not use them automatically. Straight shores and corners share compatible edge colors. Cells 8–11 are continuously joined foliage so they do not suggest a gap through a blocked tile.

`ruins_barriers_tileset.tres` has source ID 0, tile size 16 × 16, and one full-cell polygon per cell. Its physics collision layer is **4**, mask **0**, matching the original `RuinsBarriers.tres`. **All twenty-four cells block movement**, including the water-ripple cells. This resource is for this map's barriers, not for walkable floor or a decorative-only layer. Review character clearance and hitboxes in the intended scene before adopting it.

## Optional shorelines and water variation

The existing map repeats plain-water cell 0 across 180 cells. Assigning the new TileSet alone preserves the map but produces a flat pool. To add sparse ripples without changing scene files or collision, opt in after assigning the TileSet to the existing `TileMapLayer`:

```gdscript
const RuinsWater = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/RuinsWaterVariations.gd")
const RuinsBarriers = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/ruins_barriers_tileset.tres")

# On an instantiated copy of the Grassland Ruins area, after its tiles exist:
$Walls.tile_set = RuinsBarriers
var shore_report: Dictionary = RuinsWater.apply_shores($Walls)
if shore_report.unsupported > 0:
    push_warning("Some water shapes need hand-placed shore tiles")
RuinsWater.apply_water($Walls, 0)
```

`apply_shores` snapshots the layer's water cells, then uses cardinal neighbors to select straight or outer-corner shores, alternating two straight-edge textures by cell position. It fills the missing east bank and four corners in the current Grassland Ruins pond. It changes only water atlas coordinates, preserves all positions, source IDs and alternatives, and returns counts in `{changed, unsupported}`. Opposing banks on one cell, one-cell-wide channels, isolated one-cell water, and inner concave corners require shapes this strip does not contain: those cells remain unchanged and are counted as `unsupported`. Review them by hand or use the full 47-mask `../terrain/water_grass.png` set. The helper only sees source-0 water in this layer; it does not infer terrain from other layers.

Call `apply_shores` before `apply_water`. The latter only replaces source-0, alternate-0, cell-0 water with cells 17–19, based on cell position and a salt. Both operations affect the instantiated layer, not the `.tscn` file; they preserve occupied positions and full collision. Each operation is idempotent for a given unchanged map and salt. Apply them once at area setup. Changing salt later can add ripple cells to those still plain; start from an unmodified layer to choose a completely different pattern. The animation sheet in `../ambient/water_loop.png` is a separate option that requires an animation setup and is not used by this helper.

## Verification

From the repository root, run `python3 scripts/build_prototype_barriers.py` to regenerate the PNG and TileSet (Pillow required), then `python3 scripts/check_prototype_barriers.py` for palette, opacity, cell dimensions, compatible water/wood/hedge joins and all outer shore corners. Import the project with Godot 4.3 and run:

```sh
godot --headless --path . --script res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/test_ruins_barriers.gd
godot --headless --path . --script res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/test_prototype_layout.gd
```

The first check validates all twenty-four atlas cells, collision polygons, layer/mask, source ID, water variation, a 3 × 3 shoreline, unsupported inner corners and an unsupported isolated cell. The second loads the current game area, applies the optional replacement, shoreline and water variation to an instance only, and checks that all occupied positions, source IDs and alternatives stay unchanged. In a standalone pack where the game scene is absent it prints `SKIP` and exits successfully; if the scene is present but cannot load or lacks the expected layer, the check fails. These checks do not establish that the altered look or full-cell collision feels right in play.
