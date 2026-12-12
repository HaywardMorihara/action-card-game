# Optional area feedback

These display-only pixel marks describe the current game's area effects. They do not change targeting, damage, pull, collision, timing, or save data, and the live scenes do not use them. They use Endesga 16 colors, no antialiasing and nearest-neighbor sampling. They are not a substitute for testing the effects in the intended map and HUD.

| Asset | Source image | Use |
| --- | --- | --- |
| `thunderbolt_windup.png` | 804 × 201; four 201 × 201 frames left to right | Center at the effect position. Outer dashed edge marks radius 100 world units in every frame; an inner countdown fills clockwise over the four stages. Show stages 0, 1, 2, 3 from elapsed 0, 0.1625, 0.325, 0.4875 seconds, respectively; hide at 0.65 seconds. This is the windup, not the later strike animation. |
| `dark_hole_pull.png` | 235 × 235, single image | Center at the hole; cyan marks the pull radius 117. |
| `dark_hole_core_range.png` | 51 × 51, single image | Center at the hole; red/white marks show the lethal core radius 25. |

The hole cues are visible for elapsed time in `[0, 10)` seconds. Radius tests in the current scripts compare monster **centers**, inclusive of the mathematical boundary; the cues do not assert that any other point of a sprite is inside. These odd-sized images place their center pixel at the exact origin: `(100,100)`, `(117,117)` and `(25,25)`. Each has two stepped raster samples at radii `r` and `r-1`; pixel-center quantization may move a sample up to √0.5 (about 0.707) world units from its intended circle. The image's apparent edge is not a collision boundary. A fractional camera, zoom, noninteger screen scale or viewport clipping can further alter what is visible.

`PixelAreaCue.tscn` is an optional Godot 4.3 display component. It uses three precomputed Sprite2Ds, not hundreds of per-pixel nodes; no physics or independent clock. The three RGBA images total about 0.84 MiB uncompressed, before engine overhead; each visible sprite still covers its entire rectangle, including transparent pixels. Overlapping effects increase fill work. This is a resource estimate, not a measured performance benchmark. It is top-level so an effect's scale or rotation cannot change the radius, but that also means its world position must be synchronized every update. `kind` is `0` for Thunderbolt, `1` for Dark Hole; `set_effect_time(seconds)` selects the frame and visibility. Negative time hides a cue. Deleting its parent frees it normally. Choose a z-index appropriate to the game: a foreground cue is legible over actors but may cover them; game UI can cover it, and no in-world cue remains complete at viewport edges.

For an optional integration, instantiate the cue as a child of the effect and synchronize it from the **same** effect clock after updating `elapsed` and `global_position`. For example, conceptually:

```gdscript
var cue = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/area_feedback/PixelAreaCue.tscn").instantiate()
cue.kind = 0 # 1 for Dark Hole
add_child(cue)
cue.global_position = global_position
cue.set_effect_time(elapsed)
# Repeat the two assignments on each relevant process/physics tick.
```

This illustration requires adapting the effect's own update and teardown ordering; the effect must remain authoritative and the cue must be hidden or freed when the effect ends. Do not run a separate approximate timer or enlarge the existing vortex sprite to imply a radius. Thunderbolt resolves on its `_process` tick at or after 0.65 seconds; Dark Hole performs its checks in `_physics_process` and stops at or after 10 seconds. Rendering and simulation ticks can differ by a frame. The existing game already draws its own effects; test their combined appearance, overlapping effects, reduced contrast on similar terrain, camera clipping and the player's actual interaction before adopting this optional layer. Text, animation and/or audio should explain semantics; color alone is not sufficient.

Rebuild and check from the full checkout root:

```sh
python scripts/build_area_feedback.py
python scripts/check_area_feedback.py
XDG_DATA_HOME=/tmp/acg-area-check/data XDG_CONFIG_HOME=/tmp/acg-area-check/config XDG_CACHE_HOME=/tmp/acg-area-check/cache godot --headless --editor --path . --quit
XDG_DATA_HOME=/tmp/acg-area-check/data XDG_CONFIG_HOME=/tmp/acg-area-check/config XDG_CACHE_HOME=/tmp/acg-area-check/cache godot --headless --path . --script res://tools/asset_review/test_area_feedback.gd
```

Use Godot 4.3 and an isolated copy to avoid changing a working tree's import metadata. The test checks exact image sizes, palette, alpha, reproducibility, radii, frame timing and immunity to inherited scale/rotation. If current-game scripts are present, it also checks their radius and lifetime constants; in a standalone pack without `world/`, it reports that comparison as skipped. Regenerate import metadata with Godot after moving these assets to another project; the included metadata is for the current project paths.
