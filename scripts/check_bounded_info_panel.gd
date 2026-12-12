extends SceneTree

const PANEL: PackedScene = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/ui/BoundedInfoPanel.tscn")
var failures: Array[String] = []
func check(value: bool, message: String) -> void:
	if not value:
		failures.append(message)

func scene_files(path: String) -> Array[String]:
	var result: Array[String] = []
	var dir := DirAccess.open(path)
	if dir == null:
		return result
	dir.list_dir_begin()
	var item := dir.get_next()
	while item != "":
		if not item.begins_with("."):
			var child := path.path_join(item)
			if dir.current_is_dir():
				result.append_array(scene_files(child))
			elif item.ends_with(".tscn"):
				result.append(child)
		item = dir.get_next()
	return result

func _initialize() -> void:
	call_deferred("run_checks")

func run_checks() -> void:
	var panel = PANEL.instantiate()
	root.add_child(panel)
	await process_frame
	check(panel.mouse_filter == Control.MOUSE_FILTER_IGNORE, "root intercepts input")
	check(panel._panel.mouse_filter == Control.MOUSE_FILTER_IGNORE and panel._label.mouse_filter == Control.MOUSE_FILTER_IGNORE, "panel or label intercepts input")
	check(not panel._panel.visible, "panel should start hidden")
	var backing := panel._panel.get_theme_stylebox("panel") as StyleBoxFlat
	check(backing != null and backing.bg_color.is_equal_approx(Color("193d3f")) and is_equal_approx(backing.bg_color.a,1.0), "panel backing must be opaque dark teal")
	check(panel._label.get_theme_color("font_color").is_equal_approx(Color.WHITE), "panel text must be white")
	check(panel._font.fallbacks.size() == 1 and panel._font.fallbacks[0] == panel._fallback and panel._fallback.has_char(37), "bundled percent fallback missing")
	check(FileAccess.get_sha256("res://assets/art/asset_packs/rpg_asset_pack_v2.0/fonts/dejavu-sans/DejaVuSans.ttf") == "57f73e11f51999432bf7ab22ce55b6f945d5eca1bf824404cfa9ec2e3718c84e", "bundled fallback font hash mismatch")
	check(not panel._font.allow_system_fallback and not panel._fallback.allow_system_fallback, "panel must not rely on system fonts")
	check(panel._fallback.has_char(37), "packaged fallback cannot render percent")
	var safe := Rect2(0,0,480,270)
	var anchor := Rect2(210,200,60,40)
	var reserved: Array[Rect2] = [Rect2(0,0,250,42), Rect2(350,0,130,36), Rect2(0,235,480,35), Rect2(220,145,100,24)]
	var text := "Strikes the nearest foe close to your aim."
	var accepted: bool = panel.present(text, anchor, safe, reserved)
	check(accepted, "realistic card description could not be placed")
	var selected: Rect2 = panel.displayed_rect()
	check(safe.encloses(selected), "panel exceeds safe area")
	check(not selected.intersects(anchor), "panel overlaps its anchor")
	for r in reserved:
		check(not selected.intersects(r), "panel overlaps a reserved rectangle")
	await process_frame
	check(panel._panel.visible, "accepted panel is hidden")
	check(panel._label.text == text, "incorrect message")
	check(panel._label.get_line_count() > 0 and panel._label.get_visible_line_count() == panel._label.get_line_count(), "card description is clipped")
	var full_screen: Array[Rect2] = [safe]
	check(not panel.present("Tap a target", Rect2(200,90,24,24), safe, full_screen), "fully blocked viewport should fail")
	check(not panel._panel.visible and not panel.displayed_rect().has_area(), "no-fit must hide stale message")
	check(panel.last_failure == "no_fit", "no-fit failure reason was not set")
	var minus: Array[Rect2] = [Rect2(Vector2(480,270), Vector2(-480,-270))]
	check(not panel.present("Tap a target", Rect2(), safe, minus), "negative-size exclusion was ignored")
	check(not panel.present("", anchor, safe, reserved), "empty message should be rejected")
	check(not panel.present("Unsupported " + String.chr(0x10ffff), anchor, safe, reserved), "unsupported glyph should be rejected")
	check(panel.last_failure == "unsupported_glyph" and not panel._panel.visible, "unsupported glyph should report and hide")
	var long_text := "Move 25% faster for 30 seconds. " + "LongUnbrokenWordForWrappingLongUnbrokenWordForWrapping"
	var clear: Array[Rect2] = []
	check(panel.present(long_text, Rect2(240,135,16,16), safe, clear), "long message could not be placed")
	await process_frame
	check(panel._label.get_visible_line_count() == panel._label.get_line_count(), "long description is clipped vertically")
	check(panel._label.size.x <= panel.displayed_rect().size.x, "label wider than panel")
	# The standalone package omits the game. When present, check each card
	# scene description in this representative layout and font coverage.
	if DirAccess.dir_exists_absolute("res://card_game/cards"):
		var expression := RegEx.new()
		expression.compile('(?m)^card_description = "(.*)"$')
		var descriptions := 0
		for path: String in scene_files("res://card_game/cards"):
			var file := FileAccess.open(path, FileAccess.READ)
			if file == null:
				check(false, "cannot read card scene " + path)
				continue
			var match_result := expression.search(file.get_as_text())
			if match_result == null:
				continue
			var description: Variant = JSON.parse_string('"' + match_result.get_string(1) + '"')
			if not description is String:
				check(false, "could not parse description in " + path)
				continue
			descriptions += 1
			var fits: bool = panel.present(description, anchor, safe, reserved)
			check(fits, "could not place description from " + path)
			if fits:
				await process_frame
				check(panel._label.get_line_count() > 0 and panel._label.get_visible_line_count() == panel._label.get_line_count(), "clipped description from " + path)
		check(descriptions > 0, "found no card descriptions in game checkout")
		print("Checked %d game card descriptions" % descriptions)
	else:
		print("SKIP: game card scenes are absent from standalone pack")
	var invalid: Rect2 = panel.choose_rect(Vector2(300,100), Rect2(), Rect2(0,0,100,80), clear)
	check(not invalid.has_area(), "oversized panel should fail")
	panel.dismiss()
	check(not panel._panel.visible, "dismiss should hide panel")
	panel.queue_free()
	var preview_scene := load("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/ui/BoundedInfoPreview.tscn") as PackedScene
	check(preview_scene != null, "native-scale preview failed to load")
	if preview_scene:
		var preview = preview_scene.instantiate()
		root.add_child(preview)
		await process_frame
		await process_frame
		check(preview.info._panel.visible, "card mode preview has no placed panel")
		var card_rect: Rect2 = preview.info.displayed_rect()
		check(preview.safe.encloses(card_rect), "card mode exceeds safe area")
		for exclusion: Rect2 in preview.reserved:
			check(not card_rect.intersects(exclusion), "card mode intersects reserved area")
		preview._toggle_mode()
		check(preview.info._panel.visible, "aim mode preview has no placed panel")
		var aim_rect: Rect2 = preview.info.displayed_rect()
		check(preview.safe.encloses(aim_rect), "aim mode exceeds safe area")
		for exclusion: Rect2 in preview.reserved:
			check(not aim_rect.intersects(exclusion), "aim mode intersects reserved area")
		preview.queue_free()
	for failure in failures:
		printerr("ERROR: ", failure)
	if failures.is_empty():
		print("Verified bounded info placement, no-fit, input passthrough and font fallback")
		quit(0)
	else:
		printerr("%d errors" % failures.size())
		quit(1)
