# Boss blob action sheets

The supplied `entities/monsters/bosses/boss-blob.png` contains 19 cells of 80 × 80 pixels. The game currently has no boss scene or boss-specific behavior. The ordinary blob scene uses the same frame ordering for its own 16 × 16 sheet: frames 15–18 loop for idle at 0.2 seconds each and frames 0–16 loop for movement at 0.05 seconds each. `boss_blob_frames.tres` uses those same indices and timings against the **original boss sheet**; this is a suggested reuse of the ordinary blob timing, not evidence of an implemented boss encounter. The original right-facing art can be flipped horizontally for left-facing use.

The supplemental hand-drawn action sheets are in 80 × 80 cells with no spacing, one horizontal row per file. They echo the original's red body, orange highlight and dark eyes. The drawing is authored on a 16 × 16 grid and enlarged fivefold using nearest-neighbor sampling. The new action PNGs use palette colors with fully transparent or fully opaque pixels and omit the ground shadow. `boss_shadow.png` is an optional separate 80 × 80 palette-colored shadow; draw it below the actor and adjust its node opacity to suit the scene. The supplied original frames have a baked-in semitransparent black shadow, so show the separate shadow only during supplemental actions to avoid doubling it. If using a single shadow throughout, remove the original shadow in a separate editable asset first. The new shapes are alternate poses inspired by the original, not frames recovered from its source file.

| Sheet | Frames and suggested durations (seconds) | Playback |
| --- | --- | --- |
| `boss_attack.png` | compress 0.25, windup 0.35, rise 0.15, impact 0.15, recover 0.20 | once |
| `boss_hit.png` | recoil 0.12, flash 0.10, recover 0.18 | once |
| `boss_death.png` | recoil 0.15, compress 0.20, flatten 0.20, puddle 0.25, transparent 0.10 | once |

Assign `boss_blob_frames.tres` to an `AnimatedSprite2D`, use nearest-neighbor filtering, and trigger `idle`, `move`, `attack`, `hit` or `death` in controller code. The last death frame is transparent; hide the separate shadow as that frame begins. The original source sheet must remain at its pack path. The resource does not add a boss scene, collisions, health, attacks, targeting or telegraph logic; tune timings, positioning and effects against the eventual encounter. Regenerate the supplemental PNGs and resource using `python3 scripts/build_boss_actions.py` from the repository root (Pillow required).
