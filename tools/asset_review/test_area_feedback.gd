extends SceneTree

const BASE := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/area_feedback/"

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var parent := Node2D.new()
	parent.rotation = 0.4
	parent.scale = Vector2(3.0, 2.0)
	root.add_child(parent)
	var cue = load(BASE + "PixelAreaCue.tscn").instantiate()
	parent.add_child(cue)
	cue.global_position = Vector2(87.25, -21.5)
	assert(cue.top_level)
	assert(cue.global_position.is_equal_approx(Vector2(87.25, -21.5)))
	assert(cue.global_transform.x.is_equal_approx(Vector2.RIGHT))
	assert(cue.global_transform.y.is_equal_approx(Vector2.DOWN))
	var wind: Sprite2D = cue.get_node("Thunderbolt")
	var pull: Sprite2D = cue.get_node("Pull")
	var core: Sprite2D = cue.get_node("Core")
	assert(wind.hframes == 4 and wind.texture.get_size() == Vector2(804, 201))
	assert(pull.texture.get_size() == Vector2(235, 235))
	assert(core.texture.get_size() == Vector2(51, 51))
	for pair in [[-0.01, -1], [0.0, 0], [0.1624, 0], [0.1625, 1], [0.325, 2], [0.4875, 3], [0.6499, 3], [0.65, -1]]:
		cue.set_effect_time(pair[0])
		assert(wind.visible == (pair[1] >= 0))
		assert(not pull.visible and not core.visible)
		if pair[1] >= 0:
			assert(wind.frame == pair[1], str(pair))
	cue.kind = 1
	for pair in [[-0.01, false], [0.0, true], [9.999, true], [10.0, false]]:
		cue.set_effect_time(pair[0])
		assert(not wind.visible and pull.visible == pair[1] and core.visible == pair[1])
	var has_thunder := ResourceLoader.exists("res://world/attacks/PrototypeThunderbolt.gd")
	var has_hole := ResourceLoader.exists("res://world/attacks/DarkHole.gd")
	assert(has_thunder == has_hole, "Partial game checkout: area effect scripts must both be present")
	if has_thunder:
		var thunder = load("res://world/attacks/PrototypeThunderbolt.gd").get_script_constant_map()
		var hole = load("res://world/attacks/DarkHole.gd").get_script_constant_map()
		assert(is_equal_approx(thunder.RADIUS, 100.0) and is_equal_approx(thunder.WINDUP, cue.THUNDERBOLT_WINDUP))
		assert(is_equal_approx(hole.PULL_RADIUS, 117.0) and is_equal_approx(hole.CORE_RADIUS, 25.0) and is_equal_approx(hole.LIFETIME, cue.DARK_HOLE_LIFETIME))
		print("PASS: current-game radius and lifetime constants")
	else:
		print("SKIP: current-game script comparison (full game absent)")
	print("PASS: cue scene frame boundaries, origin, dimensions and parent transform")
	parent.queue_free()
	quit()
