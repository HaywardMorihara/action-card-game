# Grassland Ruins barrier alternative

`ruins_barriers.png` is a newly drawn Endesga 16, opaque 320 × 16 strip of twenty 16 × 16 cells. It was authored by `scripts/build_prototype_barriers.py` from the palette and simple shapes; no pixels were copied from the prototype image. It targets the actual `Walls` layer in the existing Grassland Ruins area, whose prototype `RuinsBarriers.tres` uses source ID 0 and atlas columns 0–11. It is an **optional alternative**: none of the live game scenes are changed by adding it.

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

The first 12 atlas coordinates preserve the original layer's category positions. The optional east shore, corners and ripple cells require placement or code; existing scene data does not use them automatically. Straight shores and corners share compatible edge colors. Cells 8–11 are continuously joined foliage so they do not suggest a gap through a blocked tile.

`ruins_barriers_tileset.tres` has source ID 0, tile size 16 × 16, and one full-cell polygon per cell. Its physics collision layer is **4**, mask **0**, matching the original `RuinsBarriers.tres`. **All twenty cells block movement**, including the water-ripple cells. This resource is for this map's barriers, not for walkable floor or a decorative-only layer. Review character clearance and hitboxes in the intended scene before adopting it.

## Water variation on the existing layout

The existing map repeats plain-water cell 0 across 180 cells. Assigning the new TileSet alone preserves the map but produces a flat pool. To add sparse ripples without changing scene files or collision, opt in after assigning the TileSet to the existing `TileMapLayer`:

```gdscript
const RuinsWater = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/RuinsWaterVariations.gd")
const RuinsBarriers = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/ruins_barriers_tileset.tres")

# On an instantiated copy of the Grassland Ruins area, after its tiles exist:
$Walls.tile_set = RuinsBarriers
RuinsWater.apply_water($Walls, 0)
```

The helper only replaces source-0, alternate-0, cell-0 water with cells 17–19, based on cell position and a salt. It leaves all positions, other cells, source IDs, alternatives and shore cells alone; all replacement cells have the same full collision. The operation affects the instantiated layer, not the `.tscn` file, and is idempotent for a given salt. Apply it once at area setup. Changing salt later can add ripple cells to those still plain; start from an unmodified layer to choose a completely different pattern. The animation sheet in `../ambient/water_loop.png` is a separate option that requires an animation setup and is not used by this helper.

## Verification

From the repository root, run `python3 scripts/build_prototype_barriers.py` to regenerate the PNG and TileSet (Pillow required), then `python3 scripts/check_prototype_barriers.py` for palette, opacity, cell dimensions, compatible water/wood/hedge joins and all outer shore corners. Import the project with Godot 4.3 and run:

```sh
godot --headless --path . --script res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/test_ruins_barriers.gd
godot --headless --path . --script res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/test_prototype_layout.gd
```

The first check validates all twenty atlas cells, collision polygons, layer/mask, source ID and the variation helper on a synthetic field. The second loads the current game area, applies the optional replacement and water variation to an instance only, and checks that all occupied positions, source IDs and alternatives stay unchanged. In a standalone pack where the game scene is absent it prints `SKIP` and exits successfully; if the scene is present but cannot load or lacks the expected layer, the check fails. These checks do not establish that the altered look or full-cell collision feels right in play.
