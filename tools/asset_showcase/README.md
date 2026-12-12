# Godot asset showcase

Open `AssetShowcase.tscn` in Godot 4.3 and choose **Run Current Scene**, or from the repository root run:

```sh
godot --headless --path . --editor --import
godot --path . tools/asset_showcase/AssetShowcase.tscn
```

This independent review scene composes the new terrain, modular village exterior, furnished interior, ruin wall and stairway, cave entrance, props, animated enemies, player and Rowan gestures, a pulsing reticle, labeled draw and new-card pickups, and card illustrations at the project's 480 × 270 viewport. The building, interior and structure views draw individual source atlas cells and sprites at native scale. The original tree provides a scale comparison.

Use the on-screen buttons, or **B** to cycle Meadow, Pond, Ruins, Village, Interior and Cave; **E** to cycle blob, seedling and boss; **A** to cycle the selected enemy's idle, move, attack, hit and death; **D** to change facing; **P** to switch the player cast/hit action; and **Space** to replay the enemy, player and Rowan animations. All three enemy sets provide four facing selections. Boss side idle/move reuse the original right-facing art, mirrored for left; the down/up views are supplemental art. The preview uses the boss facing adapter to select its separate shadow and hides each enemy's shadow when the transparent final death frame begins. Player cast/hit and Rowan talk play once on replay or facing change. One-shot actions hold their final frame; replay or change action to see them again. Buttons support mouse and touch. No gameplay scenes, saves, collisions, card logic, or maps are changed.

The scene is a composition and animation review, not proof of level readability, usable collision, game integration, or a complete asset pack. Judge actual action timing and scale in a playable area as well. For individual sheets and selectable backgrounds, generate the [offline sheet inspector](../asset_review/README.md).

After importing the project, run `godot --headless --path . --script res://tools/asset_showcase/check_showcase_enemies.gd` to check the selector, all 60 enemy/action/facing combinations, boss mirroring and legacy side frames, and death-shadow timing. This validates resource selection, not combat behavior or visual acceptance in a level.
