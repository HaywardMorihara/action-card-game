# Playable asset acceptance scene

Open `AssetPlayground.tscn` in Godot 4.3 and use **Run Current Scene**, or run from the repository root:

```sh
godot --headless --path . --editor --import
godot --path . tools/asset_playground/AssetPlayground.tscn
```

Walk **right** from Village through Cave to Ruins, and left to return. The gaps at the side edges are the transitions. Move with **WASD/arrows** or the on-screen L/U/D/R directional buttons. Approach the cache and press **E** or **Interact**; approach the blob and press **Space** or **Cast**. The blob also shows an offset warning ring when approached; this is a visibility cue for review, not a calibrated attack hit area. **F** or **Boxes** toggles yellow outlines for test collision bodies and the player's 10px capsule footprint. The player, cache and blob are y-sorted so you can walk above and below the cache to compare overlap. All controls can be clicked or tapped; on touch, hold a directional button to move. If the host project lacks one of the four `move_*` actions, the fixture temporarily supplies WASD and arrow-key bindings for that missing action. Existing actions and their bindings are left untouched, and the temporary actions are removed when the scene exits.

The scene paints the actual terrain, architecture and structure `TileSet` resources and uses the pack's player, blob, effect and interactive sprite frames at native 16px scale. Collision shapes, transitions, timings and interaction logic are **test fixtures**, not production level configurations. The village door is visibly closed and blocks the player; this fixture does not implement an enterable house. The scene does not change the existing game, save progress, perform actual card gameplay or implement cave entrances/stairs as elevation changes. Its cache resets after each room transition. Use the debug overlay to compare chosen shapes against the art; it is a review visualization, not an art-style recommendation.

After importing with Godot 4.3, run the acceptance checks:

```sh
godot --headless --path . --script res://tools/asset_playground/check_playground.gd
godot --headless --path . --script res://tools/asset_playground/check_standalone_inputs.gd
```

The checks exercise real Godot TileMap layers, the closed door, centered and off-center cave/gate collision, room transitions, cache state, an effect trigger, and keyboard movement with absent input actions. The input test also checks that an existing custom binding is preserved. They cannot replace checking the visuals, touch gestures, collision layout and animation timing in the actual game on its target devices.
