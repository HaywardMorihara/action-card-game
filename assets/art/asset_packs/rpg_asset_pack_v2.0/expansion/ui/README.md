# UI source assets

`panel_normal`, `panel_hover`, `panel_focus`, `panel_pressed`, and `panel_disabled` are 48 × 48 reference arrangements for nine-patch panels with 8-pixel margins. The edges and center may tile. Focus uses a bright pair of horizontal marks; the other states also change their material colors. Put readable text and a separate disabled-state explanation over them as needed, and check contrast in the intended layout.

`target_reticle.png` has four 16 × 16 cells in one row, a looping pulse of 0.12–0.2 seconds per frame. Its contrasting colored arms and light center are designed to remain visible over light and dark backgrounds, but the final aim location, hit area, touch input, cancellation and contrast must be tested in the game. `sprite_frames.tres` includes the `target_reticle` loop at 0.15 seconds per frame. The sprites do not implement behavior or accessibility on their own.

Regenerate the image with `python3 scripts/build_ui_art.py` (Pillow required), then regenerate the SpriteFrames resource with `python3 scripts/build_pack_spriteframes.py`. These are optional source assets; no existing GUI scenes are changed by this pack.

## Optional Godot Button Theme

`ButtonTheme.tres` is a Godot 4.3 Theme for `Button` controls. Assign it to one Button or to a container whose descendants should inherit it. It does not modify the game's `ProjectTheme.tres` or existing scenes. It sets the bundled [Yoster Island font](../../fonts/yoster-island/README.md) as the default for that subtree, uses a 12px Button font, and maps normal, hover, pressed and disabled to the corresponding texture panels. Override the font and colors when the host interface needs different glyphs, sizes or contrast; review the font's license when distributing it.

All five `StyleBoxTexture` resources have 8px texture and content margins with tiled edges and centers. Godot draws focus over the current Button style. The focused style therefore uses the transparent `panel_focus_overlay.png` with `draw_center = false`: only two light marker strips paint over the base, leaving the normal, hover or pressed state visible around them. The older `panel_focus.png` remains available as a full panel rather than an overlay. Allow at least 16px in each dimension for the margins, plus sufficient room for the text; the sample uses 32px-high buttons. The darker hover center is intentional for light-text contrast, while the brighter upper trim distinguishes hover from normal. Disabled text uses a separate light-blue color; disabled behavior, focus policy and explanations remain the application's responsibility.

Open `ThemePreview.tscn` and run the current scene at the game's 480 × 270 viewport. Its top row displays static samples, including focus over a pressed base; its lower row has real Buttons for tab focus, mouse hover and press, plus a disabled Button. This is an opt-in visual fixture, not a change to the live menus. The bundled font does not contain every Unicode glyph (for example `/` and `×`); use a font with the required coverage or provide a fallback for localized text. Check real labels, scaling, focus, contrast and input on the target devices. The automated center-color contrast measurement is not a complete accessibility or device test.

Regenerate the textures with `python3 scripts/build_ui_art.py` and the Theme with `python3 scripts/build_ui_theme.py`. After Godot import, run `godot --headless --path . --script res://scripts/check_ui_theme.gd` to check the five texture mappings, margins, tiling, focus center behavior, center text contrast, preview font glyphs, keyboard focus and real Button inheritance. Review the actual preview visually as well.

## Optional bounded information panel

`BoundedInfoPanel.tscn` is a small, opaque, high-contrast panel for a card description or aiming instruction. It is an opt-in source resource; the live game's card and aiming scenes are unchanged. It uses white text on dark teal, a duplicated [Yoster Island font](../../fonts/yoster-island/README.md) with the explicitly bundled [DejaVu Sans fallback](../../fonts/dejavu-sans/README.md) for missing glyphs such as `%`. System-font fallback is disabled. The panel wraps text and ignores mouse and touch events. The 12px colors have an 11.79:1 center contrast ratio; that measurement does not establish readability or accessibility on every display. Messages containing characters absent from both bundled fonts are rejected and hidden with `last_failure == "unsupported_glyph"`; provide and test an appropriate licensed font for additional languages or symbols before use.

Mount the scene at the full viewport origin in a screen-space `CanvasLayer` with no additional transforms. After the node is ready, call:

```gdscript
var avoid: Array[Rect2] = [hud_rect, hand_rect, pickup_label_rect, important_target_rect]
var shown: bool = info_panel.present("Tap a target", anchor_rect, safe_viewport_rect, avoid)
if not shown:
    # Choose an app-specific fallback, such as a paused detail view.
    pass
```

All rectangles must be in the same **logical viewport pixel coordinates** as the panel, not world or physical-device coordinates. `anchor_rect` is protected automatically; `safe_viewport_rect` must already account for device safe areas. The host must supply every other region that should remain unobscured, including moving HUD elements, hand, pickup labels, touch controls, other panels and gameplay targets. Negative-size anchor/exclusion rectangles are normalized; an invalid or too-small safe area is rejected. The panel checks a finite list of nearby and edge candidates and may return `false` even if an unsearched position exists. On failure it hides any previous message and clears `displayed_rect()` rather than placing over a supplied exclusion. `last_failure` reports `unsupported_glyph`, `no_fit`, `invalid_width`, or `not_ready_empty_or_invalid_area`; the caller owns the fallback behavior.

Recompute screen-space rectangles and call `present` again when the text, selected card, target, camera, viewport, scaling or any protected region moves. Call `dismiss()` on deselection or aiming cancellation. If multiple panels may coexist, include each visible panel's `displayed_rect()` in the others' exclusions. Input passes through, but a visually covered object can still be obscured: reserve meaningful gameplay areas, not just clickable controls. This resource does not calculate game HUD bounds, track objects, manage focus or input, select targets, or guarantee a layout without integration and playtesting.

Run `BoundedInfoPreview.tscn` at 480 × 270 and use **Show Hint / Show Card** or Space to switch between representative card and aiming cases. It uses pack art and illustrative fixed exclusions, not live game coordinates. Its cards extend below the viewport to reflect the current game's low hand placement seen in the baseline review; the clipped bottoms in this fixture are intentional to that comparison, not an approval of the live hand layout. `godot --headless --path . --script res://scripts/check_bounded_info_panel.gd` checks the placement contract, hidden no-fit result, input passthrough, font fallback and example layouts. Review actual rendered text and touch behavior in the consuming scene, including long/localized descriptions and resizing.

## Optional mouse cursor

`aim_cursor.png` is a separately authored 25 × 25 static pointer for mouse aiming, with its marked hotspot at **(12, 12)** in image pixels. It is not the four-cell animated `target_reticle.png` and does not change the current game's cursor art. Install it only while aiming, then restore the default on completion or cancellation:

```gdscript
var cursor := preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/ui/aim_cursor.png")
Input.set_custom_mouse_cursor(cursor, Input.CURSOR_ARROW, Vector2(12, 12))
# On completion or cancellation:
Input.set_custom_mouse_cursor(null)
```

The existing game's 25 × 25 cursor also uses a (12, 12) hotspot. At the tested 2× Web viewport, the real card-to-aim flow with this alternate cursor selected the red blob at its reported center; the browser exposed a (12, 12) CSS cursor hotspot. The reviewer also checked a synthetic cursor overlay over game backgrounds. The cursor covers much of a small target and its native appearance on other platforms and display scaling remains unverified. Review contrast and targeting on the intended devices; touch aiming uses a separate flow and needs no cursor.

Regenerate with `python3 scripts/build_aim_cursor.py`; verify pixels, palette, alpha and hotspot with `python3 scripts/check_aim_cursor.py` after Godot import. In the full game checkout, `godot --headless --path . --script res://tools/asset_review/test_aimer.gd` checks the existing cursor dimensions and touch tap/drag behavior; it skips when the game UI is absent from a standalone pack. The browser aim check is still required to verify the platform's actual hotspot mapping.
