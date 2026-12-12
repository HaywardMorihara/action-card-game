# Optional Dark Hole visual

This is an optional replacement *drawing* for the current Dark Hole, not a new attack. The pack does not install it in the live game. It has a 51 × 51 centered decorative core and four short-cluster arms that reach roughly 103 world units from the center, echoing the current effect. `arms.png` contains eight 207 × 207 frames laid out horizontally; `core.png` is a single 51 × 51 image. Both have binary alpha, no antialiasing and Endesga 16 colors. The visual is deliberately not an exact pixel copy of the original.

The artwork is not collision. Current game logic kills monster centers at radius ≤25, pulls them at 25 < radius ≤117, and stops after 10 seconds. The arm tips do **not** mark the pull boundary. For explicit area feedback, use the separate `expansion/area_feedback` cues and retain game context; some cyan arm marks share their color. Actor sizes and edge pixels do not change the center-based game tests.

`DarkHoleVisual.tscn` contains two Sprite2Ds. Bind it **after both nodes enter the tree** with `bind_effect(effect)`; the effect must be a Node2D exposing its `elapsed` property, as the current `DarkHole.gd` does. On each render update the component follows the effect's global position and its authoritative elapsed time, selects an eight-step visual approximation of the original 2.8 radians/second spin, fades during `[9.5, 10)` and hides at 10. It has no independent clock, collisions, force, damage or save state. When the bound effect leaves the tree, the visual queues itself for deletion. It remains a child of its chosen ground layer for draw order and cancels inherited translation, rotation and scale in its **world transform**; a noninvertible parent transform is unsupported. The effect updates on physics ticks; visual updates occur on render ticks and can lag by a frame.

For the current `Area.tscn`, attach the visual after the `Ground` TileMapLayer's terrain has been drawn and keep its effective z-index at -1; player and monsters at z=0 can then draw in front of the core. For example, once the effect and its area are in the tree, outside a locked physics query:

```gdscript
var art = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/dark_hole_visual/DarkHoleVisual.tscn").instantiate()
area.get_node("Ground").add_child(art)
art.bind_effect(effect)
```

If attachment is initiated during physics-query signal flushing, defer the attachment and confirm both area and effect still exist before using them. The visual is ground-owned, so effect teardown cleanup is essential; the binding supplies it. Drawing order varies by map: later siblings at the same z, walls, buildings, terrain overlays, UI, camera clipping or custom parent layers can hide it. Test the intended maps; the tested Grassland Ruins fixture placed the player above the core, although dark clothing still blends into it somewhat.

The existing effect's `_draw()` must be suppressed when this visual replaces it, otherwise its original opaque core can still cover the player. That requires a deliberate game integration (for example an effect subclass), which this pack does not perform. Preserve the original physics and call order. The previous `area_feedback` boundary component is independent: layer it appropriately if used, and do not turn either artwork into a collision shape. The reviewed capture was a clock-driven isolated game fixture, not a live cast or damage test; it does not establish layering on every map or the usability of the time window.

From the full checkout, rebuild and check:

```sh
python scripts/build_dark_hole_visual.py
python scripts/check_dark_hole_visual.py
XDG_DATA_HOME=/tmp/acg-hole-check/data XDG_CONFIG_HOME=/tmp/acg-hole-check/config XDG_CACHE_HOME=/tmp/acg-hole-check/cache godot --headless --editor --path . --quit
XDG_DATA_HOME=/tmp/acg-hole-check/data XDG_CONFIG_HOME=/tmp/acg-hole-check/config XDG_CACHE_HOME=/tmp/acg-hole-check/cache godot --headless --path . --script res://tools/asset_review/test_dark_hole_visual.gd
```

Use Godot 4.3 in an isolated project copy to avoid changing unrelated import metadata. The Python check covers palette, binary alpha, reproducibility, image dimensions and bounded animated arms. The Godot test checks frame selection, fade and lifetime, transforms, rebinding and effect-exit cleanup. When the full game is present it also compares the current radius/lifetime constants; the standalone pack reports that comparison as skipped. The two RGBA images total about 1.3 MiB uncompressed before engine overhead, and their transparent rectangular regions still incur rendering work; this is an estimate, not a measured performance benchmark.
