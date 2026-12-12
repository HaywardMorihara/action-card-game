# Godot asset showcase

Open `AssetShowcase.tscn` in Godot 4.3 and choose **Run Current Scene**, or from the repository root run:

```sh
godot --headless --path . --editor --import
godot --path . tools/asset_showcase/AssetShowcase.tscn
```

This independent review scene composes new terrain transitions, props, an animated blob, player and Rowan gestures, a pulsing target reticle, labeled draw and new-card pickups, and card illustrations at the project's 480 × 270 viewport. It also includes the original tree for scale and comparison. Use the on-screen buttons, or **B** to cycle meadow/pond/ruins, **A** to cycle idle/move/attack/hit/death, **D** to change facing, **P** to switch the player cast/hit action, and **Space** to replay the blob, player and Rowan animations. Player cast/hit and Rowan talk play once on replay or facing change. One-shot actions hold their final frame (death ends transparent); replay or change action to see them again. Buttons support mouse and touch. No gameplay scenes, saves, collisions, card logic, or maps are changed.

The scene is a composition and animation review, not proof of level readability, usable collision, game integration, or a complete asset pack. Judge actual action timing and scale in a playable area as well. For individual sheets and selectable backgrounds, generate the [offline sheet inspector](../asset_review/README.md).
