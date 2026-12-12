# UI source assets

`panel_normal`, `panel_hover`, `panel_focus`, `panel_pressed`, and `panel_disabled` are 48 × 48 reference arrangements for nine-patch panels with 8-pixel margins. The edges and center may tile. Focus uses a bright pair of horizontal marks; the other states also change their material colors. Put readable text and a separate disabled-state explanation over them as needed, and check contrast in the intended layout.

`target_reticle.png` has four 16 × 16 cells in one row, a looping pulse of 0.12–0.2 seconds per frame. Its contrasting colored arms and light center are designed to remain visible over light and dark backgrounds, but the final aim location, hit area, touch input, cancellation and contrast must be tested in the game. `sprite_frames.tres` includes the `target_reticle` loop at 0.15 seconds per frame. The sprites do not implement behavior or accessibility on their own.

Regenerate the image with `python3 scripts/build_ui_art.py` (Pillow required), then regenerate the SpriteFrames resource with `python3 scripts/build_pack_spriteframes.py`. These are optional source assets; no existing GUI scenes are changed by this pack.
