# Blob action animation sheets

This is an alternate 16 × 16 red blob, drawn to echo the original blob's red body, orange highlight, and tiny eyes. It is separate from the supplied original (`entities/monsters/blob/blob-1.png`) and from the blob already used by `BlobMonster.tscn`. No original pixels or scenes are replaced. The shapes have transparent backgrounds and use Endesga 16 colors with no antialiasing. Inspect on the intended scene background before integration.

Each PNG is arranged with a frame in each 16 × 16 cell, no margins or spacing. Rows, top to bottom, face **down, left, right, up**. The back-facing row deliberately has no eyes. The ground/contact line is at pixel y=14 when grounded; movement and the attack lunge lift the body inside the same cell. Frame counts and suggested timing:

| Sheet | Columns | Durations (seconds, left to right) | Playback |
| --- | ---: | --- | --- |
| `blob_idle.png` | 4 | 0.2, 0.2, 0.2, 0.2 | loop |
| `blob_move.png` | 4 | 0.1, 0.1, 0.1, 0.1 | loop |
| `blob_attack.png` | 5 | 0.3, 0.25, 0.1, 0.15, 0.2 | once: anticipate, rise, lunge, land, recover |
| `blob_hit.png` | 3 | 0.1, 0.1, 0.1 | once |
| `blob_death.png` | 5 | 0.1, 0.2, 0.2, 0.2, 0.1 | once; last frame is transparent |

For Godot 4, `blob_sprite_frames.tres` defines these rows as named animations such as `move_down`, `attack_left`, and `death_up`. Assign it to an `AnimatedSprite2D` and use nearest-neighbor texture filtering. The resource does not add movement, damage, hitboxes, invulnerability, or transitions between animations; the game's controller must trigger those and decide when the enemy disappears. Adapt the lunge to the game's actual attack motion and telegraph duration; the visible motion cues don't move the collision shape.

Regenerate the PNGs and the Godot resource from the repository root with `python3 scripts/build_blob_actions.py` (requires Pillow). The script is the editable source. This is an alternate animation set, not a full cast of new monsters or a replacement for player/NPC action animations.

## Player action and Rowan conversation sheets

These are supplemental poses. They do not replace or modify the original player animation or the Rowan scene. `player_cast.png` and `player_hit.png` use 18 × 18 cells, matching the 41-cell player strip in `world/player/player-spritesheet.png`: the drawing is within the inner 16 × 16 area and the outside pixel is transparent. Rows top to bottom are down, left, right and up. Each has four columns: rest, anticipation/recoil, action/follow-through, rest. The original player's semi-transparent ground shadow is deliberately omitted; add a separate shadow if desired. Suggested cast durations are 0.10, 0.15, 0.20 and 0.15 seconds; hit durations are 0.05, 0.10, 0.10 and 0.10 seconds. Both play once.

`rowan_talk.png` uses 16 × 16 cells, matching the existing static `npc-1.png` used for Rowan in Mosswood Village. Its four rows are down, left, right and up. The existing back-facing black hair, red top and blue trousers inform the new directional drawings. Columns are rest, small gesture, raised gesture, rest. Suggested durations are 0.5, 0.2, 0.4 and 0.5 seconds, played once. The first frame can serve as a static idle in each direction; this is not a walk cycle.

For Godot 4, `player_action_frames.tres` supplies `cast_down`, `hit_left`, and the other named directions; `rowan_talk_frames.tres` supplies `talk_down`, etc. These resources contain art and timing only: switch from the existing player's idle/walk/death animations explicitly and return to the appropriate idle when done. Dialogue, controls and actual damage remain in game code. Regenerate these sheets and resources with `python3 scripts/build_people_actions.py` (Pillow required). As with the blob, check the gestures and reactions at gameplay zoom before integration.

## Rowan movement and combined player resource

`rowan_idle.png` and `rowan_walk.png` each have four columns and four 16 × 16 directional rows in the same down, left, right, up order as `rowan_talk.png`. Both loop. Idle durations are 0.5, 0.5, 0.1 and 0.5 seconds; the short third frame blinks in face views and subtly shifts hair in the back view. Walk frames are 0.15 seconds each, with alternating contact and a one-pixel passing bob. All feet keep a contact line at y=14. `rowan_motion_frames.tres` exposes `idle_down`, `walk_left`, and all other directions. Check movement speed against the stride rate in game.

`player_complete_frames.tres` is an optional `AnimatedSprite2D` resource combining the existing player's original idle, walk and death atlas frames with these supplemental cast and hit sheets. It references the original supplied sheet at `res://assets/art/asset_packs/rpg_asset_pack_v2.0/player/player-spritesheet.png`; retain that path when moving the pack. Original idle/walk frame orders and timing are reproduced from `Player.tscn`; death holds the final frame for an additional 0.1 seconds, since the original's last key sits at the animation endpoint. Original frames retain their existing semitransparent ground shadow; the new action frames omit it. Existing game code uses a `Sprite2D` and `AnimationPlayer`, so adopting this resource requires deliberate node and controller changes, shadow alignment, and a gameplay test. It does not modify the current player scene.

`player_action_shadow.png` is an optional binary-alpha 18 × 18 white mask positioned for the original shadow. To match the original neutral poses, draw it directly underneath the player sprite and modulate the mask to black at 50% opacity while cast/hit sheets are active. Hide it during original idle, walk and death frames, which already contain their own semitransparent black shadow. This avoids a disappearing floor shadow between original and supplemental animations without doubling the original one. It is an art layer only; positioning and visibility must be managed by the controller.

For Rowan, `rowan_shadow.png` is a separate binary-alpha 16 × 16 white mask. Render it underneath Rowan's new idle, walk and talk art at black, 50% opacity; it reproduces the original back-facing NPC's ground shadow at rest. Do not draw it underneath the original `npc-1.png`, which already contains that shadow.

`blob_action_shadow.png` is an optional 16 × 16 white mask for the alternate blob set. Put it beneath the alternate sprite, modulated to black at 50% opacity, and hide it when death reaches its transparent final frame. The original blob sprites already bake their own shadows; avoid using the extra mask with the original sheet.

## Integrating with the current actors

The current player scene uses a `Sprite2D` and `AnimationPlayer`; the combined `SpriteFrames` resource is not a drop-in replacement for those nodes. One opt-in approach tested in an isolated copy of the game is to add a separate `AnimatedSprite2D` for the supplemental cast/hit poses and the corresponding shadow mask at the same centered origin. Hide the original sprite while a one-shot plays, leave its `AnimationPlayer` running, then restore it on `animation_finished`. Inherit the world's pause mode, give hit priority over cast, and immediately restore the original sprite if the player dies. `health_changed` fires before the player's death state is set, so inspect the resulting health and do not start a nonlethal hit overlay when health is zero. The existing death animation and its completion signal must remain in control of the loss flow.

Trigger a cast cue at the successful world effect, with a direction selected from the intended target or game design. Do not treat every `GlobalCardGame.execute` emission as a completed cast: an aimed effect can emit it once to start targeting and again when the target is selected. A canceled aim should not play a completed-cast cue. The player's current interactor rotation reflects its last movement direction and does not necessarily point toward an aimed target.

The current blob uses only horizontal idle/move animation selection, even when its movement is vertical. The new four-facing blob art would be a deliberate presentation change. `Monster.deal_damage()` currently has no nonlethal-hit signal; lethal damage calls `queue_destroy()`, which queues the actor for deletion and emits `defeated` synchronously before its pickup handling. For an opt-in nonlethal hit cue, add an explicit damage event at the gameplay integration point. For a lethal visual without changing defeat or reward timing, spawn a separately owned visual at the captured position rather than waiting for an animation on the freed actor. The asset pack does not implement these gameplay events or a blob attack.

These observations came from targeted checks using the real player and blob scenes in a temporary copy, including one-shot restoration, pause, damage cooldown and death precedence. Casting was triggered manually in that fixture; the eventual game integration still needs end-to-end aimed and non-aimed card tests, motion review and collision checks.
