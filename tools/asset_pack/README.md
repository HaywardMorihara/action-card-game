# Standalone pack export

From a clean repository checkout after committing the desired snapshot, run:

```sh
python3 tools/asset_pack/package.py /tmp/acg-pixel-pack.zip
```

The exporter needs Python, Pillow, and Git. It includes the original pack, expansion, editable art and generator scripts, Godot import metadata, review tools, and a minimal Godot 4.3 showcase project with a separate playable asset-test scene. An offline `sheets.html` gallery is embedded in the archive. It does not include the game itself; documentation links to omitted game files are rewritten to the current Git commit on GitHub. Extract the archive, import `project.godot` in Godot 4.3, and run the showcase. Run `tools/asset_playground/AssetPlayground.tscn` separately to exercise the playable review fixture. Game logic, collision, navigation, and scene integration are not included.

The exporter rejects a dirty working tree and any included files that Git does not track, including ignored files, so its file contents and GitHub links identify the same commit. For a disposable preview only, pass `--allow-dirty`; it warns that links still point to HEAD and may not match uncommitted contents. Python cache files are ignored by this check. The builder does not publish anything.

The generated project initializes its bundled Yoster font at runtime. This avoids loading its import cache before the first editor import; it does not change the live game's theme. After importing the extracted project, run `godot --headless --path . --script res://tools/asset_pack/check_standalone_font.gd` inside it to check both default and fallback fonts.

Run `python3 -m unittest discover -s tools/asset_pack -p 'test_*.py'` to verify the clean/dirty provenance guard and the standalone font files and configuration in a generated archive.
