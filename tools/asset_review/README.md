# Asset review tools

These tools inspect the RPG pack's `expansion/` folder without changing its images. Install Pillow in your own Python environment first. From the repository root:

```sh
python3 tools/asset_review/asset_review.py validate --require-imports
python3 tools/asset_review/asset_review.py gallery /tmp/acg-asset-gallery.html
```

Open the generated HTML file in a browser. It embeds the images, so it can be opened offline. Filter by filename, change the backdrop, and inspect the whole sheet. The inspector chooses default frame dimensions for known sheets, including the padded player and boss; confirm or adjust dimensions, margin and spacing from the relevant pack guide. Playback defaults to the first row; select any consecutive range and delay as needed; this does not claim to reproduce a game's actual timing or directional ordering. The gallery is a disposable review artifact; generate it outside the repository and rebuild it when assets change.

`validate` checks every expansion PNG for the documented Endesga 16 palette, fully opaque or transparent pixels, and a nonempty image. Known card, padded-player, and playmat-overlay sheets have explicit dimension checks; other dimensions that do not align to 16 pixels produce a warning for manual review. `--require-imports` fails on missing Godot `.png.import` metadata. When the pack is inside a Godot project, the validator also checks each metadata file’s `source_file` points at the actual image; it does not validate the imported cache or resource loading, so import the project in Godot as well. The default without that flag warns about missing import files so artists can check a new sheet before opening Godot. Use `--pack PATH` before the subcommand to check another directory. An image that intentionally uses a different grid or palette needs human review rather than a change to the source simply to satisfy this tool.

These checks do not establish style quality, seam correctness, animation timing, collision, licensing, or in-game readability. Inspect the images in the gallery and in a real level at gameplay zoom; use the project-specific test and export process before release.

After importing with Godot 4.3, also verify the character and boss SpriteFrames resources:

```sh
godot --headless --path . --script res://tools/asset_review/test_animation_resources.gd
```

This checks the animation counts, positive timing and atlas bounds; it does not judge whether the poses communicate their intended actions.

For the other packaged resources, run:

```sh
godot --headless --path . --script res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain/test_tilesets.gd
godot --headless --path . --script res://scripts/check_modular_tilesets.gd
godot --headless --path . --script res://scripts/verify_pack_spriteframes.gd
```

The terrain check covers all normalized masks and variations; the modular check covers configured architecture and structure cells; the SpriteFrames check compares names, bounds, timing, and loop settings with the manifest.

Run `python3 -m unittest discover -s tools/asset_review -p 'test_*.py'` for the tooling regression tests and the game-card coverage check. The latter is skipped in the standalone pack because the game's card registry and template are not included there.

The following independent checks provide additional coverage:

```sh
python3 scripts/check_terrain_joins.py
python3 scripts/check_cross_asset_parity.py
python3 scripts/check_autumn_game_layout.py
python3 scripts/check_player_animation_parity.py
python3 scripts/check_pack_footprints.py
godot --headless --path . --script res://scripts/check_pack_clearance.gd
godot --headless --path . --script res://tools/asset_playground/check_playground.gd
godot --headless --path . --script res://tools/asset_playground/check_standalone_inputs.gd
```

The layout and player-parity checks compare against the live game when its files are present and explicitly skip that comparison in the standalone pack. The footprint check similarly verifies the live player capsule when available. The clearance and playable-scene physics use review fixtures rather than level-specific collision. The input check simulates all fallback movement keys and verifies cleanup and host-binding preservation.

For the additional original animations and supplemental assets, run:

```sh
python3 scripts/check_seedling_assets.py
python3 scripts/check_boss_vertical.py
python3 scripts/check_interactive_states.py
python3 scripts/check_prototype_barriers.py
godot --headless --path . --script res://scripts/check_original_pack_animations.gd
godot --headless --path . --script res://tools/asset_showcase/check_showcase_enemies.gd
godot --headless --path . --script res://scripts/check_original_chest_visual.gd
godot --headless --path . --script res://scripts/check_interactive_states.gd
godot --headless --path . --script res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/seedling/test_seedling_frames.gd
godot --headless --path . --script res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/boss/test_boss_directions.gd
godot --headless --path . --script res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/test_ruins_barriers.gd
godot --headless --path . --script res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/test_prototype_layout.gd
```

The final check skips only when the game area is absent from a standalone package; a present but invalid or incompatible scene fails. The chest adapter test exercises its visual state transitions, not game persistence.


The chest reward persistence regression requires the full game checkout and writes a save. After importing with Godot 4.3, run it with a disposable user data directory:

```sh
TEST_DATA_DIR="$(mktemp -d)"
XDG_DATA_HOME="$TEST_DATA_DIR" ACG_CHEST_TEST_DATA_DIR="$TEST_DATA_DIR" godot --headless --path . --script res://tools/asset_review/test_chest_reward.gd
```

The test skips before touching saves if the game world is absent, as in the standalone pack; a present world with a missing chest scene fails. In the full checkout it rejects a missing or mismatched data directory. It exercises real chest and playmat signals and the GUI reveal, including save/reload while the reveal is in flight and duplicate presses; it is not an end-to-end mouse or touch playtest.


The game draw-physics regression requires the full game checkout. After importing with Godot 4.3, run:

```sh
GODOT_BIN=godot python3 tools/asset_review/check_draw_physics.py
```

Set `GODOT_BIN` to the Godot 4.3 executable if it is not on `PATH`. The wrapper uses temporary XDG directories and treats engine errors as failures even if Godot returns exit code zero. It checks selection and pickup ordering, full and empty piles, CardGame detachment, and a real Lightning Strike and dropped pickup. It skips when the game world is absent, and fails when the world exists but the pickup scene is missing. It does not replace mouse/touch or level-transition playtesting.

For a read-only comparison of literal game texture paths against decoded pack PNGs, run `python3 tools/asset_review/texture_inventory.py --check` in the full checkout. See [the texture inventory](TEXTURE_INVENTORY.md) for the mapping and its reachability, dynamic-reference and integration limits. This check skips in the standalone pack, which has no game sources.
