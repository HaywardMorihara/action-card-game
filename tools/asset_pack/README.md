# Standalone pack export

From a clean repository checkout after committing the desired snapshot, run:

```sh
python3 tools/asset_pack/package.py /tmp/acg-pixel-pack.zip
```

The exporter needs Python, Pillow, and Git. It includes the original pack, expansion, editable art and generator scripts, Godot import metadata, review tools, and a minimal Godot 4.3 showcase project with a separate playable asset-test scene. An offline `sheets.html` gallery is embedded in the archive. It does not include the game itself; documentation links to omitted game files are rewritten to the current Git commit on GitHub. Extract the archive, import `project.godot` in Godot 4.3, and run the showcase. Run `tools/asset_playground/AssetPlayground.tscn` separately to exercise the playable review fixture. Game logic, collision, navigation, and scene integration are not included.

Package from a clean working tree so its file contents and GitHub links identify the same snapshot. The builder does not publish anything.
