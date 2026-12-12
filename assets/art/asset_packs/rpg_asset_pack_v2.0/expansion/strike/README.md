# Optional pixel strike

`PixelStrike.tscn` is display-only art for the existing `LightningStrike.gd`. It does not change aim, target selection, damage, sound or the effect's lifetime. The live game does not use this scene. The 65 × 105 bolt cells are anchored at (32, 88), so their impact point sits on the host's world position. Three bolt frames display during `[0, 0.17)` seconds. The subsequent feedback starts at 0.06 seconds and ends at 0.51 seconds. Six feedback frames use the same 0.45-second interval as the current effect. The final spark frame is transparent; these are stepped pixel frames, not a physical measurement of the live procedural pulse.

Choose one of two configurations:

- `configure(24)` for **Lightning Bolt** draws the bolt and, only after `set_hit_position(world_position)`, a small 17 × 17 impact spark centered at the actual confirmed foe. A miss has no impact spark. Its 24-unit range searches for the closest qualifying monster; it is not an area hit and this visual deliberately does not draw a range ring. Capture the hit position before damage can remove the target, and omit the hit call if none qualifies.
- `configure(100)` for **Thunderbolt** draws the bolt and a 201 × 201 expanding pulse. This is post-strike feedback, not the [separate 0.65-second windup cue](../area_feedback/README.md). The pulse does not calculate or expand the actual damage area; the script's 100-unit radius remains authoritative.

Add the scene to the effect after it enters the tree; then configure it and synchronize the world position and **existing effect clock**, in that order, on every relevant update:

```gdscript
var cue = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/strike/PixelStrike.tscn").instantiate()
add_child(cue)
cue.configure(24) # or 100 for Thunderbolt
# Once the Lightning Bolt host confirms a target:
# cue.set_hit_position(confirmed_target_world_position)
# Each update while the host exists:
cue.global_position = global_position
# If following a moving confirmed foe, update the hit position here as well.
cue.set_effect_time(elapsed)
```

The cue is top-level to avoid inherited scaling or rotation. Synchronize its world position after moving its parent. The confirmed hit spark is independently world-anchored, so moving the cue does not move a stationary hit. Call `set_hit_position` again if the confirmed foe moves and the spark should follow it. `configure` returns `false` and hides the art for unsupported radii. Remove the cue with its host. Set and test z-order for the actual world and HUD: the long bolt can cover small actors, and the large pulse can extend beyond the viewport or overlap characters, labels and other effects. Only render this art in place of the host's procedural drawing, or deliberately evaluate the combined result; the scene does not suppress existing drawings. It does not supply behavior, audio, targeting, accessibility or reduced-motion handling.

The images use Endesga 16, binary alpha and nearest-neighbor rendering. They were reviewed in staged real-map captures over tan ground and a dark tile fixture; inspect them on the actual terrain and at target zoom. The bolt briefly covers a small target, and thin light marks can lose contrast on bright backgrounds. A game fixture staged confirmed hits and area pulses; its dark patch obscured the test blob, so actor layering on dark ground remains unverified. It was not a live combat or human timing test.

Regenerate with `python3 scripts/build_strike_art.py`. Run `python3 scripts/check_strike_art.py` for pixel reproducibility, palette and import metadata, and after Godot 4.3 import run `godot --headless --path . --script res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/strike/test_strike.gd` for anchoring, visibility, timing, hit/miss, invalid mode and transform checks. When the game is present it compares the current timing/radius constants; in a standalone pack it skips that comparison. Test the real card-to-aim flow, target selection and audio separately before integrating.
