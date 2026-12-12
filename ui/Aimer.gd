class_name Aimer extends Node2D

signal aim_finished(target : Vector2)

const aimer_cursor : Resource = preload("res://ui/aimer.png");

const CURSOR_HOTSPOT := Vector2(12, 12)
const TAP_THRESHOLD := 8.0

var touch_finger := -1
var touch_origin := Vector2.ZERO
var touch_dragged := false

func _ready() -> void:
	if DisplayServer.is_touchscreen_available():
		$TouchHint/Label.show()
	Input.set_custom_mouse_cursor(aimer_cursor, Input.CURSOR_ARROW, CURSOR_HOTSPOT)

func _unhandled_input(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventScreenTouch:
		if event.pressed and touch_finger == -1:
			touch_finger = event.index
			touch_origin = event.position
			touch_dragged = false
		elif event.index == touch_finger:
			touch_finger = -1
			if not event.canceled and not touch_dragged and get_viewport_rect().has_point(event.position):
				if event.position.distance_to(touch_origin) < TAP_THRESHOLD:
					_finish(get_canvas_transform().affine_inverse() * event.position)
		return
	if event is InputEventScreenDrag and event.index == touch_finger:
		touch_dragged = touch_dragged or event.position.distance_to(touch_origin) >= TAP_THRESHOLD
		return
	if event.is_action_pressed("player_select"):
		_finish(get_global_mouse_position())

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_PAUSED:
		touch_finger = -1

func _finish(target: Vector2) -> void:
	set_process_unhandled_input(false)
	Input.set_custom_mouse_cursor(null)
	aim_finished.emit(target)
	queue_free()

func _exit_tree() -> void:
	Input.set_custom_mouse_cursor(null)
