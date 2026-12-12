extends Area

const SummerRoad := preload("res://world/areas/mosswood/SummerRoad.gd")
const GATE := Vector2(-240, 104)


func _ready() -> void:
	var road := SummerRoad.new()
	if road.install(self, GATE):
		_layout(road)
	super._ready()


func _layout(road: SummerRoad) -> void:
	# Keep the two interactive doors and Rowan from the original square.
	for obj in $Objects.get_children():
		if obj != $Objects/Rowan and obj != $Objects/RuinsSign and obj != $Objects/TrailSign:
			obj.queue_free()
	$Buildings/Building.queue_free()
	$Ground.hide()
	$AreaTransitions/TrailEntrance.position = GATE
	$AreaTransitions/RuinsEntrance.position.y = GATE.y
	var camera := $Player/Camera2D as Camera2D
	camera.limit_left = -440
	camera.limit_right = 326
	camera.limit_top = -76
	camera.limit_bottom = 252
	road.lane(-7, 19)
	road.gate_verges()
	road.block(195, 89, 420, 14)
	road.block(400, 0, 12, 184)
	road.block(-16, 0, 12, 184)
	road.block(195, -110, 420, 16)
	road.block(27, -45, 10, 20)
	road.block(350, -45, 10, 20)
	road.block(306, -65, 35, 18)

	_house($Buildings/Home, road.sheets.houses, Vector2(0, 32), 960)
	_house($Buildings/HouseEnterable1, road.sheets.houses, Vector2(-193, 5), 576)
	_square(road)
	_market(road)
	_gardens(road)
	_sign($Objects/TrailSign, Vector2(-175, 75), "Mosswood Trail")
	_sign($Objects/RuinsSign, Vector2(122, 75), "Grassland Ruins")
	_place_rowan()


func _place_rowan() -> void:
	var rowan := $Objects/Rowan as Sprite2D
	rowan.position.x = -26
	# Enlarge the sprite independently of the controls and collision shapes.
	var sprite := Sprite2D.new()
	sprite.texture = rowan.texture
	sprite.flip_h = true
	sprite.scale = Vector2(2, 2)
	sprite.position.y = -8
	rowan.texture = null
	rowan.add_child(sprite)
	$Objects/Rowan/Talk.position.y = -47
	# Give the larger characters room to face one another in conversation.
	var feet := CircleShape2D.new()
	feet.radius = 10
	$Objects/Rowan/Body/CollisionShape2D.shape = feet
	var reach := CircleShape2D.new()
	reach.radius = 15
	$Objects/Rowan/Interactive/CollisionShape2D.shape = reach
	$Objects/Rowan/Speech.position = Vector2(-40, -122)
	var greeting := $Objects/Rowan/Speech/Margin/Content/Greeting as Label
	greeting.autowrap_mode = TextServer.AUTOWRAP_OFF
	greeting.text = "Mosswood Trail is west of\nthe red stall. Ruins east.\nSave at your home playmat."
	$Objects/Rowan/Speech.size = Vector2(228, 70)


func _house(house: BuildingEnterable, sheet: Texture2D, door: Vector2, left: int) -> void:
	house.position = door
	house.hframes = 1
	house.texture = sheet
	house.region_enabled = true
	house.region_rect = Rect2(left, 98, 192, 160)
	house.offset.y = -80
	house.area_transition.position = Vector2(0, -6)
	house.get_node("StaticBody2D/CollisionPolygon2D").polygon = PackedVector2Array([
		Vector2(-80, -90), Vector2(80, -90), Vector2(80, 0), Vector2(-80, 0)
	])


func _square(road: SummerRoad) -> void:
	# Lay a warm cobble apron under the market, ending where the lane narrows.
	for x in range(96, 321, 32):
		for y in range(-64, 65, 32):
			var u := 0 if x == 96 else (64 if x == 320 else 32)
			var v := 0 if y == -64 else (64 if y == 64 else 32)
			road.prop("cobblestone_tiles_brown", Rect2(u, v, 32, 32), x, y).z_index = -1


func _market(road: SummerRoad) -> void:
	var stall := road.prop("market_assets", Rect2(184, 6, 84, 98), 131, -44)
	var merchant := Sprite2D.new()
	merchant.texture = road.sheets.food_merchant_spritesheet
	merchant.hframes = 4
	merchant.vframes = 3
	merchant.position.y = -49
	merchant.show_behind_parent = true
	stall.add_child(merchant)
	var idle := merchant.create_tween().set_loops()
	idle.tween_property(merchant, "frame", 3, 0.7)
	idle.tween_callback(merchant.set_frame.bind(0)).set_delay(0.2)
	road.block(134, -61, 70, 32)
	road.prop("market_assets", Rect2(33, 192, 48, 46), 80, -38)
	road.block(80, -47, 42, 20)
	for i in 3:
		var produce := road.prop("market_assets", Rect2(258 + 21 * i, 208, 21, 28), 110 + i * 21, -44)
		produce.offset.y -= 20
	road.prop("market_assets", Rect2(84, 200, 32, 36), 174, -33)
	road.block(174, -42, 23, 16)


func _gardens(road: SummerRoad) -> void:
	for x in [-166, -78, 396, 490]:
		road.prop("nature_assets", Rect2(0, 0, 103, 140), x, -44)
		road.patch(x - 23, -32, 1)
		road.block(x, -58, 24, 22)
	road.turf(332, -14, 6)
	road.turf(94, 130, 10)
	road.patch(35, 78, 1)
	road.patch(394, 81, 2)
	road.flowers(67, 64, 1)
	road.flowers(17, 58, 3)
	road.flowers(78, -14, 0)
	road.prop("assets", Rect2(343, 571, 24, 29), 41, 42)
	road.prop("assets", Rect2(343, 571, 24, 29), -74, -4)
	for x in [72, 157, 303, 388]:
		road.prop("wooden_fence", Rect2(0, 0, 96, 32), x, 94)
		road.patch(x - 22, 114, 2)
		road.flowers(x, 78, 1)
		road.flowers(x + 18, 115, 3)
	road.prop("nature_assets", Rect2(112, 158, 63, 31), 240, 84)
	road.block(240, 78, 54, 12)
	road.patch(305, -57, 1)
	road.flowers(315, -36, 2)
	road.prop("nature_assets", Rect2(67, 152, 35, 42), 192, -57)
	road.block(192, -66, 32, 16)
	road.prop("assets", Rect2(14, 680, 44, 55), 350, -35)
	road.prop("assets", Rect2(14, 680, 44, 55), 27, -35).flip_h = true


func _sign(label: Label, at: Vector2, title: String) -> void:
	label.text = title
	label.size = Vector2(112, 18)
	label.position = at - Vector2(56, 18)
	label.z_index = 1
	label.add_theme_color_override("font_color", Color("fff1c9"))
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("38231ff2")
	panel.set_corner_radius_all(3)
	label.add_theme_stylebox_override("normal", panel)


func _process(_delta: float) -> void:
	if $Ground.visible:
		return
	for label: Label in [$Objects/TrailSign, $Objects/RuinsSign]:
		var x := label.get_global_transform_with_canvas().origin.x
		var margin := minf(x, get_viewport_rect().size.x - x - label.size.x)
		var over_player := label.get_rect().intersects(Rect2(player.position - Vector2(11, 24), Vector2(22, 32)))
		label.modulate.a = 0.0 if over_player else clampf(margin / 8.0, 0, 1)
