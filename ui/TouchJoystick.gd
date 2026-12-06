class_name TouchJoystick extends Node2D

const RADIUS := 25.0
const DEAD_ZONE := 0.18
const INSET := Vector2(34, 116)

var finger := -1
var thumb_offset := Vector2.ZERO

func _ready() -> void:
	get_viewport().size_changed.connect(_position_pad)
	_position_pad()

func _position_pad() -> void:
	var viewport_rect := get_viewport_rect()
	position = Vector2(viewport_rect.position.x + INSET.x, viewport_rect.end.y - INSET.y)
	reset()

func contains(viewport_position: Vector2) -> bool:
	return visible and (get_global_transform_with_canvas().affine_inverse() * viewport_position).length() <= RADIUS

func handle_touch(event: InputEvent) -> bool:
	if event is InputEventScreenTouch:
		if event.pressed and finger == -1 and contains(event.position):
			finger = event.index
			_update_thumb(event.position)
			return true
		if not event.pressed and event.index == finger:
			reset()
			return true
	elif event is InputEventScreenDrag and event.index == finger:
		_update_thumb(event.position)
		return true
	return false

func reset() -> void:
	finger = -1
	thumb_offset = Vector2.ZERO
	GlobalAccess.touch_movement = Vector2.ZERO
	queue_redraw()

func _update_thumb(viewport_position: Vector2) -> void:
	var offset := get_global_transform_with_canvas().affine_inverse() * viewport_position
	thumb_offset = offset.limit_length(RADIUS)
	var strength := inverse_lerp(DEAD_ZONE, 1.0, thumb_offset.length() / RADIUS)
	GlobalAccess.touch_movement = thumb_offset.normalized() * maxf(0.0, strength)
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS, Color(0.08, 0.09, 0.12, 0.48), true, -1, true)
	draw_arc(Vector2.ZERO, RADIUS - 1, 0, TAU, 48, Color(1, 1, 1, 0.65), 1.5, true)
	draw_circle(thumb_offset, 10, Color(0.9, 0.93, 1, 0.65), true, -1, true)
