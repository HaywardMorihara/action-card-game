extends "res://world/areas/mosswood/SummerRoad.gd"

const OAK := Rect2(174, 30, 170, 210)
const PINE := Rect2(360, 26, 152, 214)
const CROOKED := Rect2(0, 0, 160, 240)


func arrange(area: Area) -> void:
	if not install(area, area.get_node("VillageExit").position):
		return
	area.get_node("Player/Camera2D").limit_right = 746
	# Leave the west end of the encounter in its original tiles.
	for obj in area.get_node("Objects").get_children():
		if obj.position.x >= 140:
			obj.queue_free()
	area.get_node("Ground").z_index = -3
	lane(-15, 5)
	for x in [-473, -295, -148, 38]:
		turf(x, -14, 6)
		turf(x - 33, 132, 7)
		for dx in [0, 40, 80, 120]:
			var y := -60 if dx == 80 else -47
			patch(x + dx, y, dx / 40)
			flowers(x + dx - 10, y + 18, 4)
	# Keep the path open and block only the woodland edge.
	block(-171, -63, 606, 48)
	block(-170, 74, 608, 16)
	gate_verges()
	for x in [-490, -380, -270, -130, 50, 150]:
		prop("assets", PINE, x, -69)
	for x in [-433, -182, 97]:
		prop("assets", OAK, x, -15)
		prop("assets", Rect2(245, 490, 48, 43), x - 40, -46)
		patch(x + 33, -49, 1)
		flowers(x - 21, -31, 3)
	prop("assets", CROOKED, -312, -18)
	prop("assets", Rect2(241, 258, 89, 49), -92, -46)
	prop("assets", Rect2(412, 520, 24, 31), -130, -32)
	prop("assets", Rect2(18, 263, 96, 41), -277, -35)
	for x in [-463, -300, -215, -81, 83]:
		patch(x, 109, 1)
		patch(x + 37, 94, 2)
		flowers(x + 7, 69, 0)
		prop("assets", Rect2(287, 490, 49, 46), x - 40, 102)
		prop("assets", Rect2(434, 495, 35, 24), x - 22, 111)
	for x in [-343, -66, 124]:
		prop("assets", Rect2(0, 320, 120, 156), x, -26)
	for x in [-394, -146, 160]:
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
	area.get_node("Player/Interactor").rotation_degrees = 90
