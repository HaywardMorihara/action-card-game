# Gameplay sprites

These are new source sprites for the original 16-pixel direction. They do **not** replace or modify the existing game scenes. Each PNG is one horizontal strip of 16 × 16 RGBA frames with no padding. Frame indices are zero-based, left to right. All colors are Endesga 16, with fully transparent empty pixels. Use nearest-neighbor filtering and integer scaling. Bottom-contact sprites are anchored to the tile floor; effects are generally centered on their target; bottom-align the water splash with the ground.

| Sheet | Frames and playback | Purpose |
| --- | --- | --- |
| `cache_open.png` | 0 closed; 1 anticipation; 2–4 opening; 5 open. Play 1–5 once at 0.12 s/frame and hold 5; 0 and 5 can be static states. | Warm wooden cache with a hinged lid and a glint on release. Persist the open state in the game rather than replaying on load. |
| `reward_draw.png` | 0–3 loop, 0.18 s/frame. | A gold stack indicates a draw from the equipped deck. |
| `reward_heal.png` | 0–3 loop, 0.18 s/frame. | A red medicine bottle with a white cross indicates healing. |
| `reward_new_card.png` | 0–3 loop, 0.18 s/frame. | An upright cyan card with a plus indicates a permanent collection reward. |
| `garden_states.png` | 0 seed mound; 1 dry sprout; 2 watered sprout; 3 flower. Display as static states. | A small environment interaction for the candidate garden; game logic determines transitions. |
| `seal_states.png` | 0 sealed; 1 unlock flash; 2 open. Show 1 for approximately 0.15 s, then hold 2. | A small ruin cache or switch; retain the open state in the game. |
| `water_cast.png` | 0–5 once, 0.10 s/frame. | A falling drop and ground splash. Place the bottom edge at the ground impact point. |
| `lightning_strike.png` | 0–4 once, 0.08 s/frame. | A quick lightning strike and dispersing sparks. |
| `hit_impact.png` | 0–3 once, 0.08 s/frame. | A brief impact flash. |
| `heal_glimmer.png` | 0–3 loop, 0.15 s/frame; stop when the healing action ends. | Transparent glints to layer over the healed character. |
| `attack_telegraph.png` | 0–3 loop, 0.12 s/frame; remove on attack resolution. | A dashed warning marker; the game must also communicate the attack timing and area by behavior and sound. |

Pickup silhouettes are intentionally different so color is not their only distinction. Show contextual names or tooltips such as “Draw”, “Heal”, and “New card” so the distinction between a temporary draw and permanent ownership is explicit. Validate contrast, timing and visual hierarchy in the actual game area, particularly on bright or similarly colored terrain. Timings are starting values, not a substitute for a playtest. These sheets do not supply collision, save state, interaction scripts, audio or card logic. The garden and seal are illustrative assets for the candidate expedition, not a change to that milestone's design.

Regenerate the PNGs from the repository root with `python3 scripts/build_gameplay_assets.py` (Pillow required). The script is the editable source and regenerates only this directory's PNGs.

## Godot SpriteFrames

`sprite_frames.tres` provides named animations for these sheets. Assign it to an `AnimatedSprite2D`; animation names and the per-frame timings are defined in the adjacent manifest at `../sprite_frames_manifest.json`. The resource contains visual frames only: choose when to play, hold or hide them and supply the actual game behavior. For one-shot cues, handle `animation_finished` to hide them or switch to the appropriate static state. Single-frame state animations are non-looping; explicitly set them when state changes.

From the repository root, regenerate all four sets with `python3 scripts/build_pack_spriteframes.py`. After importing the project in Godot 4.3, check names, frames, source regions, bounds, timings and loop flags with `godot --headless --path . --script res://scripts/verify_pack_spriteframes.gd`.
