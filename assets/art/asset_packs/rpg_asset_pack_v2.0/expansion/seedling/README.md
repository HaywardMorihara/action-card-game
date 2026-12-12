# Seedling animations

The supplied four-pose `../enemy_seedling.png` remains unchanged. These are supplemental animations for the same small potted sprout: the down-facing neutral pose is identical to the supplied first frame. They provide art and timing only; the game does not currently implement this enemy, its collision, its attack, or its death.

Every cell is 16 × 16 pixels, with no margin or spacing. Each sheet has four rows: down, left, right, up. In each row frames run left to right:

| Sheet | Count | Suggested durations (seconds) | Playback |
| --- | ---: | --- | --- |
| `seedling_idle.png` | 4 | 0.2, 0.2, 0.2, 0.2 | loop |
| `seedling_move.png` | 4 | 0.1, 0.1, 0.1, 0.1 | loop: two ground contacts and two lifted poses |
| `seedling_attack.png` | 5 | 0.15, 0.25, 0.15, 0.15, 0.20 | once: rest, anticipation, rise, release, recover |
| `seedling_hit.png` | 3 | 0.10, 0.10, 0.15 | once |
| `seedling_death.png` | 5 | 0.15, 0.20, 0.20, 0.25, 0.10 | once; the final frame is transparent |

The green version uses yellow flecks as an undirected release cue; they do not implement a projectile or define game mechanics. Its hit animation uses a brief warm crown flash instead. Grounded pot bottoms meet y=14; the movement lift raises the pot one pixel. `seedling_frames.tres` contains named `idle_down`, `move_left`, `attack_up`, etc., for an `AnimatedSprite2D`. Use nearest-neighbor filtering and let controller code select facing, trigger one-shots and return to idle.

`seedling_shadow.png` is a binary-alpha white 16 × 16 mask. If a ground shadow is wanted, render it underneath the sprite, tinted black at 50% opacity, and hide it when the transparent final death frame begins. The sprites themselves have no baked shadow. Check pot placement, animation speed, hit feedback and the action cue against the eventual encounter in game.

Build the sheets and SpriteFrames with `python3 scripts/build_seedling_animations.py` (Pillow required). Verify pixel bounds, palette and preservation of the original with `python3 scripts/check_seedling_assets.py`. After importing in Godot 4.3, `godot --headless --path . --script res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/seedling/test_seedling_frames.gd` verifies both variants' animation regions, durations and loop settings. `godot --headless --path . --script res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/seedling/test_seedling_playback.gd` additionally exercises both variants' hit and death one-shots and final-frame timing.

### Optional amber foliage

The original green crown uses the same green as the game's meadow grass, so it can disappear against broad, unbroken meadow at gameplay scale. `amber/seedling_frames.tres` provides an optional orange-crowned version with the same animation names, timing, dimensions, silhouette and shared shadow mask. It uses small red release flecks and a whole-crown red hit flash; these preserve the distinction between the two actions and improve contrast over yellow sand. The original green and four-pose sheets remain unchanged.

In isolated gameplay-scale comparisons, the amber version was more legible on meadow, tan path, dark cave and yellow sand. It can blend into orange autumn terrain; the original green version may be clearer there. Neither palette is guaranteed to work against every surface or lighting treatment. Choose the variant for the whole travel area, check the attack/hit cues against that terrain, and use a contrasting clearing where neither option reads. These are presentation options, not automatic biome selection or gameplay behavior.

An independent art review examined gameplay-scale samples from an isolated StartingArea fixture on meadow, tan path, cave and sand, including time-sampled idle, movement, attack, hit and death, plus separately stepped hit/death frames. The reviewer found the amber crown legible in those fixtures and distinguished the red release flecks from the red hit flash. Orange autumn terrain and a live enemy encounter were not reviewed; the biome choice, collision, readability during combat and final timing remain to be validated in context.
