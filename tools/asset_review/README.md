# Asset review tools

These tools inspect the RPG pack's `expansion/` folder without changing its images. Install Pillow in your own Python environment first. From the repository root:

```sh
python3 tools/asset_review/asset_review.py validate --require-imports
python3 tools/asset_review/asset_review.py gallery /tmp/acg-asset-gallery.html
```

Open the generated HTML file in a browser. It embeds the images, so it can be opened offline. Filter by filename, change the backdrop, inspect the whole sheet, and set the frame dimensions, margin and spacing from the relevant pack guide. You can preview a consecutive range of frames with a chosen delay; this does not claim to reproduce a game's actual timing or directional ordering. The gallery is a disposable review artifact; generate it outside the repository and rebuild it when assets change.

`validate` checks every expansion PNG for the documented Endesga 16 palette, fully opaque or transparent pixels, and a nonempty image. Dimensions that do not align to 16 pixels produce a warning for manual review, since a card illustration may legitimately use another size. `--require-imports` also fails on missing Godot `.png.import` metadata (presence only; import the project in Godot to validate the resources). The default without that flag warns about missing import files so artists can check a new sheet before opening Godot. Use `--pack PATH` before the subcommand to check another directory. An image that intentionally uses a different grid or palette needs human review rather than a change to the source simply to satisfy this tool.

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
