# Existing interactive feedback

These optional sprites address visual feedback for behavior that already exists in `Playmat.gd`, `TreasureChest.gd`, `Pickup.gd` and `JackOLantern.tscn`. They do not modify those scenes or implement interaction, save logic, collision, audio, or persistence. Use nearest-neighbor filtering. All sprites use Endesga 16 and binary transparency.

| Animation | Source and cell size | Playback and intended event |
| --- | --- | --- |
| `playmat_focus` | `playmat_focus.png`, 32 × 21, four cells | Loop at 0.20s/frame while the playmat's options are shown; hide when `_exit_interaction` hides them. |
| `playmat_saved` | `playmat_saved.png`, 32 × 21, five cells | One shot at 0.14s/frame **after** `GlobalState.save_complete`, matching the existing “Saved!” UI. Final frame is transparent. Do not use it to imply that a save succeeded when a request is merely made. |
| `playmat_shuffle` | `playmat_shuffle.png`, 32 × 21, five cells | One shot at 0.10s/frame on the existing Shuffle action. It is an action cue, not proof that cards moved; preserve explanatory UI and handle a rejected or empty operation separately. |
| `pickup_collect` | `pickup_collect.png`, 16 × 16, five cells | One shot at 0.10s/frame when a pickup is successfully collected. The last frame is transparent. The current pickup queues itself for deletion immediately, so a persistent sibling effect or a deferred deletion is needed to show this cue; the art alone does not change that behavior. |
| `jack_o_lantern_flicker` | `jack_o_lantern_flicker.png`, 16 × 16, four cells | Loop with uneven frame durations 0.15, 0.075, 0.375 and 0.15 seconds. This is a separately drawn alternative to the existing game's flicker state. It uses the supplied pack's pumpkin as a style reference and does **not** copy the later game-only frame; it is not pixel-identical to it. |

The playmat overlays are centered with **zero positional offset** over any of the original playmat's 24 × 13 frames: each 32 × 21 overlay adds four pixels of transparent margin on every side. They are not replacement 24 × 13 frames. Put the overlay above the mat without intercepting input. On the first frame the focus marks lie outside the original mat area. Retain the actual menu and text so success, availability and action meaning are not communicated by color alone. Check the overlays against each mat and the terrain at gameplay zoom.

The original pack already provides a three-frame chest with closed and open states; the game also has a chest-opening animation. The expansion's `../gameplay/cache_open.png` and `sprite_frames.tres` provide an additional independently drawn chest with separate closed, opening and open animations. An unavailable draw pickup can reuse `../card_effects/action_rejected.png` with explicit contextual text; the existing pickup script currently has only a TODO for that message. Permanent-card pickups already display their card name and art. None of these optional overlays replaces that information.

## Godot 4.3

Assign `sprite_frames.tres` to an `AnimatedSprite2D` and choose one of the animation names in the table. The playmat and pickup effects are overlays, not drop-in replacements for the current `Sprite2D`/`AnimationPlayer` nodes. For one-shots, hide or remove the overlay after `animation_finished`; a later `playmat_focus` can then resume if options are still shown. The lantern sheet has four frames, so a consumer of the original three-frame `Sprite2D` must configure a four-frame sheet or use the provided `AnimatedSprite2D`; do not reuse the old frame indices or assume the current animation script can consume it unchanged.

Regenerate with `python3 scripts/build_interactive_states.py` (Pillow required). Validate pixel dimensions, palette, alpha and event framing with `python3 scripts/check_interactive_states.py`. After importing with Godot 4.3, run `godot --headless --path . --script res://scripts/check_interactive_states.gd` to verify named resource animations, source regions and playback properties. The effects remain unintegrated until scene owners wire them to real events and check timing, depth and readability on the intended maps.
