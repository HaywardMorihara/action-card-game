extends SceneTree

const BASE := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/dark_hole_visual/"
var failures := 0

class TestEffect extends Node2D:
	var elapsed := 0.0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var ground := Node2D.new()
	ground.position = Vector2(32, -19)
	ground.rotation = 0.4
	ground.scale = Vector2(3, 2)
	root.add_child(ground)
	var effect := TestEffect.new()
	effect.position = Vector2(87.25, -21.5)
	root.add_child(effect)
	var art = load(BASE + "DarkHoleVisual.tscn").instantiate()
	ground.add_child(art)
	check(not art.visible, "Unbound art must start hidden")
	check(art.get_node("Arms").texture.get_size() == Vector2(1656,207), "Arm sheet dimensions")
	check(art.get_node("Core").texture.get_size() == Vector2(51,51), "Core dimensions")
	art.bind_effect(effect)
	check(art.visible, "Binding active effect must show art")
	check(art.global_position.is_equal_approx(effect.global_position), "Art must follow world position")
	check(art.global_transform.x.is_equal_approx(Vector2.RIGHT), "Parent rotation/scale must not stretch x axis")
	check(art.global_transform.y.is_equal_approx(Vector2.DOWN), "Parent rotation/scale must not stretch y axis")
	for t in [-0.1, 0.0, 0.07, 0.35, 2.0, 9.5, 9.75, 9.999, 10.0]:
		effect.elapsed = t
		effect.position += Vector2(1.0, 0.5)
		art._process(0.0)
		check(art.visible == (t >= 0.0 and t < 10.0), "Visibility at %.4f" % t)
		check(art.global_position.is_equal_approx(effect.global_position), "Position at %.4f" % t)
		if art.visible:
			var frame = mini(int(floor(fposmod(t*2.8, TAU/4.0)*8.0/(TAU/4.0))),7)
			check(art.get_node("Arms").frame == frame, "Animation at %.4f" % t)
			check(is_equal_approx(art.modulate.a,minf(1.0,(10.0-t)*2.0)), "Fade at %.4f" % t)
	# Rebinding must disconnect the previous effect; teardown of the currently
	# bound effect must delete the Ground-owned visual.
	var replacement := TestEffect.new()
	root.add_child(replacement)
	art.bind_effect(replacement)
	effect.queue_free()
	await process_frame
	await process_frame
	check(is_instance_valid(art), "Old effect teardown freed rebound visual")
	replacement.queue_free()
	await process_frame
	await process_frame
	check(not is_instance_valid(art), "Bound effect teardown left visual behind")
	if ResourceLoader.exists("res://world/attacks/DarkHole.gd"):
		var values = load("res://world/attacks/DarkHole.gd").get_script_constant_map()
		check(is_equal_approx(values.LIFETIME,10.0), "Game lifetime changed")
		check(is_equal_approx(values.PULL_RADIUS,117.0) and is_equal_approx(values.CORE_RADIUS,25.0), "Game radii changed")
		print("PASS: current-game Dark Hole constants" if failures == 0 else "FAIL: current-game constants or earlier checks")
	elif DirAccess.dir_exists_absolute("res://world"):
		check(false, "Game world exists but Dark Hole script is missing")
	else:
		print("SKIP: current-game Dark Hole comparison (full game absent)")
	ground.queue_free()
	print("PASS: clock, fade, transformed parent, rebind and teardown" if failures == 0 else "FAIL: %d checks" % failures)
	quit(0 if failures == 0 else 1)
