extends SceneTree
## Checks fallback physical keyboard input without assuming a project input map.

const ACTION_KEYS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"move_up": [KEY_W, KEY_UP],
	"move_down": [KEY_S, KEY_DOWN],
}
const DIRECTIONS := {
	"move_left": Vector2.LEFT,
	"move_right": Vector2.RIGHT,
	"move_up": Vector2.UP,
	"move_down": Vector2.DOWN,
}


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	# The script runs in its own Godot process; remove host actions only here to
	# reproduce the standalone project, without touching project.godot on disk.
	for action_name: String in ACTION_KEYS:
		if InputMap.has_action(action_name):
			InputMap.erase_action(action_name)
	var scene = load("res://tools/asset_playground/AssetPlayground.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	await physics_frame
	for action_name: String in ACTION_KEYS:
		if not InputMap.has_action(action_name) or InputMap.action_get_events(action_name).size() != 2:
			_fail("Fallback missing or incomplete: " + action_name)
			return
		for keycode: int in ACTION_KEYS[action_name]:
			# An open patch avoids both the building and the cache collision.
			scene.player.position = Vector2(210, 135)
			await physics_frame
			var start: Vector2 = scene.player.position
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			event.pressed = true
			Input.parse_input_event(event)
			await create_timer(0.18).timeout
			event = InputEventKey.new()
			event.physical_keycode = keycode
			event.pressed = false
			Input.parse_input_event(event)
			await physics_frame
			var displacement: Vector2 = scene.player.position - start
			if displacement.dot(DIRECTIONS[action_name]) < 5.0:
				_fail("Physical key %d did not move %s: %s" % [keycode, action_name, displacement])
				return
	scene.queue_free()
	await process_frame
	for action_name: String in ACTION_KEYS:
		if InputMap.has_action(action_name):
			_fail("Temporary action remained after scene exit: " + action_name)
			return
	# A host's existing mapping is not replaced, supplemented or removed.
	InputMap.add_action("move_right", 0.3)
	var custom := InputEventKey.new()
	custom.physical_keycode = KEY_J
	InputMap.action_add_event("move_right", custom)
	var second = load("res://tools/asset_playground/AssetPlayground.tscn").instantiate()
	root.add_child(second)
	await process_frame
	var events := InputMap.action_get_events("move_right")
	if events.size() != 1 or events[0].physical_keycode != KEY_J or not is_equal_approx(InputMap.action_get_deadzone("move_right"), 0.3):
		_fail("Existing custom action was changed")
		return
	second.queue_free()
	await process_frame
	if not InputMap.has_action("move_right") or InputMap.action_get_events("move_right").size() != 1:
		_fail("Existing custom action was removed on exit")
		return
	InputMap.erase_action("move_right")
	print("PASS: absent actions gain WASD/arrows, all eight physical keys move the player, temporary actions clean up, and an existing custom action is preserved")
	quit(0)


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
