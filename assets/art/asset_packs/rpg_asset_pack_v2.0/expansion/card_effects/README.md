# Card action feedback

These optional source sprites address actions already implemented in [PrototypeCardEffect.gd](../../../../../../card_game/effects/PrototypeCardEffect.gd). They do not change the running game, implement mechanics, or replace text. Every frame is a separate cell in one horizontal strip, with no margin or spacing. Colors are Endesga 16; transparent pixels have no partial alpha. Anchor sprites at their center unless noted. Frame indexes start at zero; use nearest-neighbor filtering.

| Sheet | Cell, frames and suggested playback | Existing use |
| --- | --- | --- |
| `card_draw.png` | 16 × 16, 5 frames, 0.10 s each once | Injection and Berzerker request a draw; the right-pointing route and card indicate arrival. Anchor at the actual draw-pile/hand UI and label the destination. Existing draw pickups have their own art. |
| `card_recover.png` | 16 × 16, 5 frames, 0.10 s each once | Potion and Quick Bandage return discard cards to the draw pile. The left-pointing return arrow and card differ from draw. Anchor at the actual discard/draw-pile UI and label the destination. |
| `card_banish.png` | 16 × 16, 5 frames, 0.10 s each once | Banish removes the selected card for the run. Play by that selected card after confirmation and label it “Banish” to distinguish it from discard. |
| `ingredient_mix.png` | 16 × 16, 5 frames, 0.12 s each once | The valid Mandrake, Dragon's Blood and Belladonna pairs combine; a root and bottle converge to a flash. Show resulting status as text; the same cue alone cannot explain different outcomes. |
| `speed_dust.png` | 16 × 16, 4 frames, 0.12 s each loop while moving | Fast Feet and the Mandrake/Dragon's Blood mix increase speed. Anchor at the player's feet; flip horizontally for movement in the opposite direction and stop when the relevant effect ends. |
| `dark_hole_core.png` | 32 × 32, 4 frames, 0.15 s each loop | Dark Hole's central vortex. Center it at the selected world target. This is a visual core only: the current script has a 25-pixel core and a 117-pixel pull radius, so neither gameplay radius nor target selection should be inferred from this sprite. Use separate area feedback. |
| `action_rejected.png` | 16 × 16, 4 frames, 0.12 s each once | An illegal or unavailable card play. Pair with the existing explicit explanation in the UI; color and symbol alone are insufficient. |

Fireball has a flying/explosion animation in the game, and `../gameplay/lightning_strike.png` provides a proposed pixel strike. Regroup shuffles and redraws; use the recover cue followed by the draw cue only if the actual timing and card destinations are clear. These timings are initial recommendations and must be checked in the hand/deck interface and with mouse and touch. Respect paused play, target location, sound and reduced-motion settings when integrating. None of the sheets changes hit detection, speed, ownership, or save state.

Regenerate with `python3 scripts/build_card_effects.py` from the repository root (Pillow required).

## Godot SpriteFrames

`sprite_frames.tres` provides named animations for these sheets. Assign it to an `AnimatedSprite2D`; animation names and the per-frame timings are defined in the adjacent manifest at `../sprite_frames_manifest.json`. The resource contains visual frames only: choose when to play, hold or hide them and supply the actual game behavior. For one-shot cues, handle `animation_finished` to hide them or switch to the appropriate static state. Single-frame state animations are non-looping; explicitly set them when state changes.

From the repository root, regenerate all four sets with `python3 scripts/build_pack_spriteframes.py`. After importing the project in Godot 4.3, check names, frames, source regions, bounds, timings and loop flags with `godot --headless --path . --script res://scripts/verify_pack_spriteframes.gd`.
