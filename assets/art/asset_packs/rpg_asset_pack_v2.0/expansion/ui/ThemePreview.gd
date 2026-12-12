extends Control
## Independent 480×270 visual sample. It does not change the game's Theme.
const BUTTON_THEME: Theme = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/ui/ButtonTheme.tres")

class StateSample extends Control:
	var box: StyleBox
	var focus_box: StyleBox
	func _draw() -> void:
		if box:
			draw_style_box(box, Rect2(Vector2.ZERO, size))
		if focus_box:
			draw_style_box(focus_box, Rect2(Vector2.ZERO, size))

func _ready() -> void:
	theme = BUTTON_THEME
	var background := ColorRect.new()
	background.color = Color("193d3f")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var content := VBoxContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.offset_left = 12
	content.offset_right = -12
	content.offset_top = 10
	content.offset_bottom = -10
	content.add_theme_constant_override("separation", 8)
	add_child(content)
	_add_label(content, "BUTTON THEME 480 x 270", 14)
	_add_label(content, "Static samples: focus is drawn over pressed", 10)
	var samples := HBoxContainer.new()
	samples.add_theme_constant_override("separation", 4)
	content.add_child(samples)
	for item in [["NORMAL", "normal"], ["HOVER", "hover"], ["PRESSED", "pressed"], ["DISABLED", "disabled"], ["FOCUS", "pressed"]]:
		var sample := StateSample.new()
		sample.custom_minimum_size = Vector2(84, 32)
		sample.box = BUTTON_THEME.get_stylebox(item[1], "Button")
		if item[0] == "FOCUS":
			sample.focus_box = BUTTON_THEME.get_stylebox("focus", "Button")
		samples.add_child(sample)
		var label := Label.new()
		label.text = item[0]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if item[0] == "DISABLED":
			label.add_theme_color_override("font_color", Color("afbfd2"))
		sample.add_child(label)
	_add_label(content, "Real buttons: tab to focus; hover and press", 10)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	content.add_child(buttons)
	var first: Button
	for title in ["Ready", "Next", "Disabled"]:
		var button := Button.new()
		button.text = title
		button.custom_minimum_size = Vector2(112, 32)
		button.disabled = title == "Disabled"
		buttons.add_child(button)
		if first == null:
			first = button
	if first:
		first.grab_focus.call_deferred()
	_add_label(content, "Preview only - states do not change game UI", 10)

func _add_label(parent: Node, text: String, point_size: int) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", point_size)
	label.add_theme_color_override("font_color", Color("ffffff"))
	parent.add_child(label)
