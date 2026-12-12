extends Control
## Optional viewport-space information panel. The host supplies all exclusions.
## This is not wired to the live game's cards, hint, HUD or input.

const PIXEL_FONT: FontFile = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/fonts/yoster-island/yoster.ttf")
const BUNDLED_FALLBACK: FontFile = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/fonts/dejavu-sans/DejaVuSans.ttf")
const INK := Color("ffffff")
const BACKGROUND := Color("193d3f")
const PADDING := 6.0
const GAP := 6.0
@export_range(64, 480, 1) var maximum_width := 192.0
@export_range(8, 32, 1) var text_size := 12

var _panel: Panel
var _label: Label
var _font: FontFile
var _fallback: FontFile
var _current_rect := Rect2()
var last_failure := ""

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Duplicate the shared font before assigning the packaged fallback.
	# Yoster lacks e.g. '%' in the existing Fast Feet description.
	_font = PIXEL_FONT.duplicate(true) as FontFile
	_fallback = BUNDLED_FALLBACK.duplicate(true) as FontFile
	_font.allow_system_fallback = false
	_fallback.allow_system_fallback = false
	_font.fallbacks = [_fallback]
	_panel = Panel.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = BACKGROUND
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_constant_override("line_spacing", 0)
	_label.add_theme_color_override("font_color", INK)
	_label.add_theme_font_override("font", _font)
	_label.add_theme_font_size_override("font_size", text_size)
	_panel.add_child(_label)
	_panel.hide()

static func choose_rect(panel_size: Vector2, anchor: Rect2, safe_area: Rect2, exclusions: Array[Rect2]) -> Rect2:
	## Returns an empty Rect2 when no candidate is safe. All coordinates are
	## viewport-local pixels. The anchor is also considered a protected area.
	if panel_size.x <= 0 or panel_size.y <= 0 or safe_area.size.x <= 0 or safe_area.size.y <= 0 or not safe_area.has_area() or panel_size.x > safe_area.size.x or panel_size.y > safe_area.size.y:
		return Rect2()
	var target := anchor.abs()
	var middle := target.get_center()
	var candidates: Array[Vector2] = [
		Vector2(middle.x - panel_size.x / 2, target.position.y - GAP - panel_size.y),
		Vector2(middle.x - panel_size.x / 2, target.end.y + GAP),
		Vector2(target.position.x - GAP - panel_size.x, middle.y - panel_size.y / 2),
		Vector2(target.end.x + GAP, middle.y - panel_size.y / 2),
		Vector2(safe_area.position.x, safe_area.get_center().y - panel_size.y / 2),
		Vector2(safe_area.end.x - panel_size.x, safe_area.get_center().y - panel_size.y / 2),
		Vector2(safe_area.get_center().x - panel_size.x / 2, safe_area.position.y),
		Vector2(safe_area.get_center().x - panel_size.x / 2, safe_area.end.y - panel_size.y),
		Vector2(safe_area.position.x, safe_area.position.y),
		Vector2(safe_area.end.x - panel_size.x, safe_area.position.y),
		Vector2(safe_area.position.x, safe_area.end.y - panel_size.y),
		Vector2(safe_area.end.x - panel_size.x, safe_area.end.y - panel_size.y),
	]
	for candidate in candidates:
		var p := Vector2(clampf(candidate.x, safe_area.position.x, safe_area.end.x - panel_size.x), clampf(candidate.y, safe_area.position.y, safe_area.end.y - panel_size.y)).round()
		var rect := Rect2(p, panel_size)
		if not safe_area.encloses(rect) or (target.has_area() and rect.intersects(target)):
			continue
		var blocked := false
		for exclusion in exclusions:
			var protected_rect := exclusion.abs()
			if protected_rect.has_area() and rect.intersects(protected_rect):
				blocked = true
				break
		if not blocked:
			return rect
	return Rect2()

func present(message: String, anchor: Rect2, safe_area: Rect2, exclusions: Array[Rect2]) -> bool:
	## Call after _ready. Re-run when text, layout, camera, HUD or viewport moves.
	## Returns false and hides if the text or panel cannot be safely positioned.
	last_failure = ""
	if _panel == null or message.strip_edges().is_empty() or safe_area.size.x <= 2 * PADDING:
		dismiss()
		last_failure = "not_ready_empty_or_invalid_area"
		return false
	for i in message.length():
		var code := message.unicode_at(i)
		if code != 10 and code != 32 and not _font.has_char(code) and not _fallback.has_char(code):
			dismiss()
			last_failure = "unsupported_glyph"
			return false
	var natural_width := 0.0
	for line: String in message.split("\n"):
		natural_width = maxf(natural_width, _font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, text_size).x)
	var width := minf(minf(maximum_width, floorf(safe_area.size.x)), maxf(64.0, ceilf(natural_width + 2 * PADDING)))
	if width <= 2 * PADDING:
		dismiss()
		last_failure = "invalid_width"
		return false
	var inner_width := width - 2 * PADDING
	var bounds := _font.get_multiline_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, inner_width, text_size, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_GRAPHEME_BOUND)
	var size := Vector2(width, ceilf(maxf(float(text_size), bounds.y)) + 2 * PADDING)
	var chosen := choose_rect(size, anchor, safe_area, exclusions)
	if not chosen.has_area():
		dismiss()
		last_failure = "no_fit"
		return false
	_label.text = message
	_label.position = Vector2(PADDING, PADDING)
	_label.size = Vector2(inner_width, size.y - 2 * PADDING)
	_panel.position = chosen.position
	_panel.size = chosen.size
	_current_rect = chosen
	_panel.show()
	return true

func dismiss() -> void:
	_current_rect = Rect2()
	if _panel != null:
		_panel.hide()

func displayed_rect() -> Rect2:
	return _current_rect
