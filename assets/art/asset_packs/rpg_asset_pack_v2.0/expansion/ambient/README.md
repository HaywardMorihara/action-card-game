# Ambient animation loops

Each image is a horizontal strip of 16 × 16 frames with no padding, using Endesga 16 colors. Water, grass, reeds, and fireflies have four frames; snowfall and leaves have sixteen. `water_loop.png` is opaque blue; every tile border remains the same blue in every frame, allowing adjacent water cells to meet. Start with 0.3 seconds per frame and vary phase per cell. Its color matches `terrain/water_ground.png`; when using a shoreline, keep the boundary tiles static or author matching transition frames so the edge and water timing agree.

`marsh_reeds.png` is a four-frame transparent reed cluster for the dark marsh palette; try 0.25 seconds per frame. `grass_wind.png` is a transparent overlay for green grass, anchored at the bottom of the cell; try 0.2 seconds per frame and stagger nearby clumps. `autumn_leaves.png`, `snowfall.png`, and `fireflies.png` are transparent ambient overlays; try 0.25, 0.2, and 0.4 seconds per frame respectively. Leaves and snow move one pixel per frame and wrap over the tile boundary; synchronize the phase across adjacent tiles so particles pass continuously. Stagger separate patches, not neighboring repeating tiles. These overlays are not collision, weather simulation, or lighting and should be used sparsely enough to keep characters and pickups readable. Verify snow on the chosen background and supply appropriate contrast with terrain.

Regenerate with `python3 scripts/build_ambient_art.py` (Pillow required). Run `python3 scripts/check_ambient_art.py` to verify water borders and the periodic snow/leaf wrap. The game does not automatically play these loops; set nearest-neighbor filtering and integrate timing and phase in the relevant scene.

## Godot SpriteFrames

`sprite_frames.tres` provides named animations for these sheets. Assign it to an `AnimatedSprite2D`; animation names and the per-frame timings are defined in the adjacent manifest at `../sprite_frames_manifest.json`. The resource contains visual frames only: choose when to play, hold or hide them and supply the actual game behavior. For one-shot cues, handle `animation_finished` to hide them or switch to the appropriate static state. Single-frame state animations are non-looping; explicitly set them when state changes.

From the repository root, regenerate all four sets with `python3 scripts/build_pack_spriteframes.py`. After importing the project in Godot 4.3, check names, frames, source regions, bounds, timings and loop flags with `godot --headless --path . --script res://scripts/verify_pack_spriteframes.gd`.
