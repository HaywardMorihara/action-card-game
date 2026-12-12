# Original CC0 animation frames for Godot

`sprite_frames.tres` references the unchanged supplied v2.0 PNG files. Their original [pack README](../README.md) declares the supplied archive CC0. These resources contain texture regions and timing, not gameplay behavior, collisions, sound, interaction or save state. Assign the resource to an `AnimatedSprite2D` in Godot 4.3 and select the names below. Use nearest-neighbor filtering. Frame numbers are zero-based in each original sheet. Hold static states until the game changes them.

| Animation | Original PNG layout and source frames | Timing and playback |
| --- | --- | --- |
| `fireball_flying` | [`fireball.png`](../attacks/fireball.png): 9 horizontal 16 × 16 cells; 0, 1, 2, 3 | Loop, 0.05 s each (20 fps). |
| `fireball_exploding` | Same sheet; 4, 5, 6, 7, 8 | Once, 0.05 s each. The consumer must hide/free the effect after it finishes. |
| `chest_closed` | [`treasure_chest.png`](../interactives/treasure_chest.png): 3 horizontal **17 × 17** cells; 0 | Static closed state. |
| `chest_opening` | Same sheet; 0, 1 | Once, 0.1 s each; on finish switch to `chest_open` immediately. |
| `chest_open` | Same sheet; 2 | Static open state. |
| `chest_closing` | Same sheet; 2, 1 | Once, 0.1 s each; on finish switch to `chest_closed` immediately. |
| `draw_pickup_idle` | [`draw_pickup.png`](../pickups/draw_pickup.png): 3 horizontal 16 × 16 cells; 0, 1, 2, 1 | Loop, 0.2 s each. |
| `hot_chocolate_idle` | [`hot-chocolate.png`](../decoratives/christmas/hot-chocolate.png): 4 horizontal 8 × 8 cells; 0, 1, 2, 3 | Loop, 0.2 s each. |
| `christmas_lights_idle` | [`christmas-lights.png`](../decoratives/christmas/christmas-lights.png): 32 × 48 pixels. Use the **left 16 × 16 column**, top to bottom: (0,0), (0,16), (0,32). | Loop, 0.5 s each. The right column is not part of this game animation. |

## Optional chest visual adapter

Attach [`ChestVisual.gd`](ChestVisual.gd) to an `AnimatedSprite2D` to use the supplied chest frames with endpoint switching. If the node has no SpriteFrames assigned, the adapter loads `sprite_frames.tres` automatically. A custom SpriteFrames resource must provide the same four `chest_*` animation names, ordering and frame durations. Set the exported `initially_open` value for a fresh node, or apply saved state with `set_open_immediate(saved_open)` before or after the node enters the tree. The adapter does not read or write saves. Call `set_open(true)` to open and `set_open(false)` to close; the animation-finished signal automatically selects the appropriate held endpoint.

Repeated requests toward the current target do not restart the animation. If a direction is reversed while the first endpoint frame is still visible, the adapter returns to that endpoint immediately. If reversed on the middle frame, it keeps that frame visible and reverses the progress through it. `set_open_immediate` cancels an in-flight transition. Do not separately call `play()` or set `animation` on the adapted node, because the adapter tracks the desired state. Interaction, collisions, sound and persistence remain the caller's responsibility.

Check endpoint, saved-state and reversal behavior after Godot import with `godot --headless --path . --script res://scripts/check_original_chest_visual.gd`.

## Chest endpoint compatibility

The game's `TreasureChest.tscn` uses `AnimationPlayer` keys at 0.0, 0.1 and **0.2 seconds**, with the last frame at the animation endpoint and held afterward. SpriteFrames requires positive frame durations; adding frame 2 as a third 0.1-second transition frame would delay `animation_finished` until 0.3 seconds. The two-frame transition plus explicit endpoint state above reproduces the visual changes and completion time when the handler switches state at `animation_finished`. A plain `AnimatedSprite2D` does not select that state automatically. The adapter above handles it; if using the SpriteFrames without that adapter, connect `animation_finished` and use:

```gdscript
func _on_sprite_animation_finished() -> void:
    match sprite.animation:
        &"chest_opening": sprite.play("chest_open")
        &"chest_closing": sprite.play("chest_closed")
```

Here `sprite` is the consumer's `AnimatedSprite2D`. The `match` guard ignores the subsequent completion of a one-frame static animation, so it does not repeatedly restart it. The original game scene's behavior and save handling remain separate; this resource does not alter them. Review timing against the actual interaction and ensure saved open chests begin in `chest_open` without replaying the transition.

## Rebuild and check

From the repository root, run `python3 scripts/build_original_pack_animations.py` (Python standard library only). It verifies the five supplied source PNG hashes and dimensions before generating the resource. After importing with Godot 4.3, run:

```sh
godot --headless --path . --script res://scripts/check_original_pack_animations.gd
```

The independent Godot check validates the supplied source hashes, animation names, frame counts and order, atlas paths and bounds, per-frame timings and loop flags. These are source assets; the existing game's scenes continue to use their own resources.
