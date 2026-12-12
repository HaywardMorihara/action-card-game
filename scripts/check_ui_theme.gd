extends SceneTree

const BASE := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/ui/"
const THEME_PATH := BASE + "ButtonTheme.tres"
const PREVIEW_PATH := BASE + "ThemePreview.tscn"
const STATES := ["normal", "hover", "pressed", "disabled", "focus"]
var failures: Array[String] = []

func check(value: bool, message: String) -> void:
	if not value:
		failures.append(message)

func linear_component(v: float) -> float:
	return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)

func luminance(color: Color) -> float:
	return 0.2126 * linear_component(color.r) + 0.7152 * linear_component(color.g) + 0.0722 * linear_component(color.b)

func contrast(a: Color, b: Color) -> float:
	var one := luminance(a)
	var two := luminance(b)
	return (maxf(one, two) + 0.05) / (minf(one, two) + 0.05)

func _initialize() -> void:
	call_deferred("run_checks")

func run_checks() -> void:
	var theme := load(THEME_PATH) as Theme
	if theme == null:
		printerr("Cannot load ", THEME_PATH)
		quit(1)
		return
	check(theme.default_font != null, "default font missing")
	check(theme.default_font_size == 12, "default font size mismatch")
	for state: String in STATES:
		var box := theme.get_stylebox(state, "Button") as StyleBoxTexture
		if box == null or box.texture == null:
			check(false, state + " missing StyleBoxTexture/texture")
			continue
		var expected_file := "panel_focus_overlay.png" if state == "focus" else "panel_" + state + ".png"
		check(box.texture.resource_path == BASE + expected_file, state + " wrong texture")
		check(box.texture.get_size() == Vector2(48,48), state + " wrong dimensions")
		for side: String in ["left", "top", "right", "bottom"]:
			check(is_equal_approx(box.get("texture_margin_" + side), 8.0), state + " wrong texture margin " + side)
			check(is_equal_approx(box.get("content_margin_" + side), 8.0), state + " wrong content margin " + side)
		check(box.axis_stretch_horizontal == StyleBoxTexture.AXIS_STRETCH_MODE_TILE and box.axis_stretch_vertical == StyleBoxTexture.AXIS_STRETCH_MODE_TILE, state + " should tile")
		check(box.draw_center == (state != "focus"), state + " incorrect focus overlay center")
		if state == "focus":
			var overlay := box.texture.get_image()
			if overlay == null:
				check(false, "focus texture image unavailable")
			else:
				for y in range(48):
					for x in range(48):
						var is_mark := x >= 12 and x <= 35 and ((y >= 4 and y <= 5) or (y >= 42 and y <= 43))
						var alpha := overlay.get_pixel(x,y).a
						check(is_equal_approx(alpha, 1.0 if is_mark else 0.0), "focus overlay should contain only its two marker strips")
		else:
			var image := box.texture.get_image()
			if image == null:
				check(false, state + " texture image unavailable")
				continue
			var color_name := "font_color" if state == "normal" else "font_" + state + "_color"
			var value := contrast(theme.get_color(color_name,"Button"), image.get_pixel(24,24))
			check(value >= 4.5, "%s center text contrast %.2f below 4.5" % [state,value])
			print("%s center contrast %.2f:1" % [state,value])
	var packed := load(PREVIEW_PATH) as PackedScene
	if packed == null:
		check(false, "preview scene failed to load")
	else:
		var preview := packed.instantiate() as Control
		root.add_child(preview)
		await process_frame
		await process_frame
		var text_nodes := preview.find_children("*", "Label", true, false) + preview.find_children("*", "Button", true, false)
		for control: Control in text_nodes:
			var caption: String = control.text
			for i in caption.length():
				var character := caption.unicode_at(i)
				if character != 32:
					check(theme.default_font.has_char(character), "preview font lacks glyph U+%04X" % character)
		var buttons := preview.find_children("*", "Button", true, false)
		check(buttons.size() == 3, "preview should have three real Buttons")
		if buttons.size() == 3:
			check(buttons[0].has_focus(), "preview initial keyboard focus missing")
			check(buttons[2].disabled, "preview disabled Button is enabled")
			for button: Button in buttons:
				check(button.get_theme_stylebox("normal") == theme.get_stylebox("normal", "Button"), "preview button did not inherit theme")
		preview.queue_free()
	for message in failures:
		printerr("ERROR: ", message)
	if failures.is_empty():
		print("Verified five Theme states, text contrast and preview controls")
		quit(0)
	else:
		printerr("%d errors" % failures.size())
		quit(1)
