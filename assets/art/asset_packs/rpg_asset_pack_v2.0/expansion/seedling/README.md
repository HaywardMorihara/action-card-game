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

The yellow flecks are an undirected release cue; they do not implement a projectile or define game mechanics. The hit animation uses a brief warm crown flash instead. Grounded pot bottoms meet y=14; the movement lift raises the pot one pixel. `seedling_frames.tres` contains named `idle_down`, `move_left`, `attack_up`, etc., for an `AnimatedSprite2D`. Use nearest-neighbor filtering and let controller code select facing, trigger one-shots and return to idle.

`seedling_shadow.png` is a binary-alpha white 16 × 16 mask. If a ground shadow is wanted, render it underneath the sprite, tinted black at 50% opacity, and hide it when the transparent final death frame begins. The sprites themselves have no baked shadow. Check pot placement, animation speed, hit feedback and the action cue against the eventual encounter in game.

Build the sheets and SpriteFrames with `python3 scripts/build_seedling_animations.py` (Pillow required). Verify pixel bounds, palette and preservation of the original with `python3 scripts/check_seedling_assets.py`. After importing in Godot 4.3, `godot --headless --path . --script res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/seedling/test_seedling_frames.gd` verifies every animation's regions, durations and loop settings.

### Meadow contrast

The original green crown uses the same green as the game's meadow grass, so it can disappear against a broad, unbroken grass background at gameplay scale. Place the green version against a sufficiently large contrasting area, such as an earth clearing covering its whole travel space, and verify its attack and hit poses against that scene. The cave and earth comparisons were more legible, but placement and lighting still need review in the final area. An amber foliage experiment improved the meadow silhouette, but it has not been finalized: it can blend with orange autumn terrain, and its yellow hit flash needs further evaluation on sand. No alternate palette is included in this pack yet.
