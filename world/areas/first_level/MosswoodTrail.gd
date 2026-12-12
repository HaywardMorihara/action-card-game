extends "res://world/areas/mosswood/SummerRoad.gd"

const OAK := Rect2(174, 30, 170, 210)
const PINE := Rect2(360, 26, 152, 214)
const CROOKED := Rect2(0, 0, 160, 240)


func arrange(area: Area) -> void:
	if not install(area, area.get_node("VillageExit").position):
		return
	var camera := area.get_node("Player/Camera2D") as Camera2D
	camera.limit_left = -208
	camera.limit_right = 746
	area.get_node("Player/Interactor").rotation_degrees = 90
	for obj in area.get_node("Objects").get_children():
		obj.queue_free()
	area.get_node("Ground").hide()
	area.get_node("Edge/West").position.x = -137
	lane(-26, 5)
	_woodland()
	_river()
	_camp()


func _woodland() -> void:
	for x in [-473, -295, -148, 38]:
		turf(x, -14, 6)
		turf(x - 33, 132, 7)
		for dx in [0, 40, 80, 120]:
			var y := -60 if dx == 80 else -47
			patch(x + dx, y, dx / 40)
			flowers(x + dx - 10, y + 18, 4)
	# Keep the path open and block only the woodland edge.
	block(-176, -63, 616, 48)
	block(-175, 74, 618, 16)
	gate_verges()
	for x in [-422, -304, -178, -38, 87, 180]:
		prop("assets", PINE, x, -69)
	for x in [-410, -182, 97]:
		prop("assets", OAK, x, -15)
		prop("assets", Rect2(245, 490, 48, 43), x - 40, -46)
		patch(x + 33, -49, 1)
		flowers(x - 21, -31, 3)
	prop("assets", CROOKED, -312, -18)
	prop("assets", Rect2(241, 258, 89, 49), -92, -46)
	prop("assets", Rect2(412, 520, 24, 31), -130, -32)
	prop("assets", Rect2(18, 263, 96, 41), -277, -35)
	for x in [-396, -300, -215, -81, 83]:
		patch(x, 109, 1)
		patch(x + 37, 94, 2)
		flowers(x + 7, 69, 0)
		prop("assets", Rect2(287, 490, 49, 46), x - 40, 102)
		prop("assets", Rect2(434, 495, 35, 24), x - 22, 111)
	for x in [-343, -66, 124]:
		prop("assets", Rect2(0, 320, 120, 156), x, -26)
	for x in [-400, -146, 160]:
		prop("assets", Rect2(0, 320, 120, 156), x, 211)
	for x in [-397, -240, -114, 48]:
		prop("assets", Rect2(343, 571, 24, 29), x, 56 if x == -240 else 48)
		flowers(x + 16, 59, 3)
		flowers(x - 15, -17, 2)
	# Low banks break up the road edge without covering the fighting lane.
	patch(-360, 77, 0)
	patch(-226, 85, 3)
	patch(-252, 92, 0)
	prop("assets", Rect2(245, 574, 43, 35), -285, 61)
	prop("assets", Rect2(292, 579, 42, 28), -317, 65)
	prop("assets", Rect2(341, 571, 27, 28), -145, -2)
	prop("assets", Rect2(435, 523, 28, 28), -199, -17)
	prop("assets", Rect2(13, 679, 45, 56), 6, -43)


# Coordinates are relative to the village gate at world (620, 148).
# Keep feet inside the ropes so the bridge can draw as one piece.
func _river() -> void:
	var atlas := ground.tile_set.get_source(0) as TileSetAtlasSource
	var bank_west := Vector2i(2, 1)
	var water := Vector2i(7, 1)
	var bank_east := Vector2i(0, 1)
	for tile in [bank_west, water, bank_east]:
		atlas.create_tile(tile)
	for y in range(-7, 7):
		ground.set_cell(Vector2i(-19, y), 0, bank_west)
		ground.set_cell(Vector2i(-18, y), 0, water)
		ground.set_cell(Vector2i(-17, y), 0, water)
		ground.set_cell(Vector2i(-16, y), 0, bank_east)

	prop("assets", Rect2(104, 760, 164, 82), -544, 48).z_index = -1
	_bridge_rail(-11, -1)
	_bridge_rail(19, 1)
	for point in [Vector2i(-566, -64), Vector2i(-520, -108), Vector2i(-541, 89)]:
		prop("assets", Rect2(377, 496, 31, 20), point.x, point.y)
		prop("assets", Rect2(377, 519, 31, 19), point.x + 13, point.y + 11)
	prop("assets", Rect2(244, 644, 53, 45), -578, 113)
	prop("assets", Rect2(298, 644, 53, 45), -501, -36)
	patch(-467, 88, 1)
	patch(-473, -27, 2)
	flowers(-472, 57, 1)


# Bevel the ends so a slightly off-centre approach slides onto the deck.
func _bridge_rail(y: int, side: int) -> void:
	var bank := StaticBody2D.new()
	bank.collision_layer = 4
	bank.collision_mask = 0
	bank.position = Vector2(-544, y)
	var rail := CollisionPolygon2D.new()
	rail.polygon = PackedVector2Array([
		Vector2(-88, side * 126), Vector2(-88, side * 20),
		Vector2(-58, 0), Vector2(58, 0),
		Vector2(88, side * 20), Vector2(88, side * 126),
	])
	bank.add_child(rail)
	add_child(bank)


func _camp() -> void:
	# End the lane in the hedge instead of suggesting another exit.
	for x in [-26, -25]:
		for y in [-1, 0, 1]:
			ground.set_cell(Vector2i(x, y), 0, GRASS)
	turf(-812, -12, 7)
	turf(-803, 142, 6)
	prop("assets", PINE, -725, -67)
	prop("assets", OAK, -804, -12)
	prop("assets", CROOKED, -641, -60)
	prop("assets", Rect2(300, 769, 96, 76), -693, -24)
	prop("assets", Rect2(312, 704, 64, 56), -633, -19)
	prop("assets", Rect2(11, 264, 105, 40), -690, 89)
	prop("assets", Rect2(0, 320, 120, 156), -765, 195)
	for x in [-818, -772, -735, -670]:
		patch(x, 90, 1)
		flowers(x + 4, 66, 2)
		flowers(x - 9, -21, 3)
	patch(-776, -39, 2)
	patch(-771, -6, 1)
	patch(-775, 28, 2)
	patch(-771, 59, 2)
	flowers(-799, 35, 3)
	flowers(-741, 54, 0)
	prop("assets", Rect2(244, 490, 48, 43), -748, -25)
	prop("assets", Rect2(258, 706, 13, 30), -642, 60).z_index = -1
	prop("assets", Rect2(15, 680, 42, 25), -642, 49)
	block(-694, -62, 188, 96)
	block(-694, 96, 188, 74)
