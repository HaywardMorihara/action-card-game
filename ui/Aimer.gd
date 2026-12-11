class_name Aimer extends Node2D

signal aim_finished(target: Vector2)
signal canceled

const INK := Color("#243637")
const PAPER := Color("#fcf1c9")
const LIGHT := Color("#b3e7ff")

var radius := 0.0
var highlight_target: Callable
var touch_mode := false
var touch_finger := -1
var pointer_visible := false
var pointer := Vector2.ZERO
var finished := false

@onready var bar: Control = $Overlay/Bar
@onready var hint: Label = $Overlay/Bar/Hint

func _ready() -> void:
	$Overlay/Bar/Cancel.pressed.connect(_cancel)
	set_touch_hint(touch_mode)
	if not touch_mode:
		_update_pointer(get_viewport().get_mouse_position())

func configure(card: Card, aim_radius: float, highlight: Callable, touch: bool) -> void:
	$Overlay/Bar/Title.text = card.card_name
	radius = aim_radius
	highlight_target = highlight
	touch_mode = touch

func set_touch_hint(touch: bool) -> void:
	touch_mode = touch
	hint.text = "Touch and slide. Lift to cast." if touch else "Point and click to cast."

func _field_contains(point: Vector2) -> bool:
	return get_viewport_rect().has_point(point) and not bar.get_global_rect().has_point(point)

func _update_pointer(point: Vector2) -> void:
	pointer = to_local(get_canvas_transform().affine_inverse() * point)
	pointer_visible = _field_contains(point)
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if finished or event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventMouseMotion:
		set_touch_hint(false)
		_update_pointer(event.position)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			_cancel()
		elif event.button_index == MOUSE_BUTTON_LEFT and _field_contains(event.position):
			_cast(event.position)
	elif event is InputEventScreenTouch:
		set_touch_hint(true)
		if event.pressed and touch_finger == -1 and _field_contains(event.position):
			touch_finger = event.index
			_update_pointer(event.position)
		elif not event.pressed and event.index == touch_finger:
			touch_finger = -1
			if not event.canceled and _field_contains(event.position):
				_cast(event.position)
			else:
				_cancel()
	elif event is InputEventScreenDrag and event.index == touch_finger:
		_update_pointer(event.position)

func _cast(point: Vector2) -> void:
	finished = true
	get_viewport().set_input_as_handled()
	aim_finished.emit(get_canvas_transform().affine_inverse() * point)

func _cancel() -> void:
	finished = true
	get_viewport().set_input_as_handled()
	canceled.emit()

func _draw() -> void:
	if not pointer_visible or finished:
		return
	var player := to_local(GlobalAccess.world.player.global_position)
	if radius > 0.0:
		draw_circle(pointer, radius, Color(0.54, 0.85, 0.95, 0.15))
		draw_arc(pointer, radius, 0, TAU, 64, INK, 2)
		draw_arc(pointer, radius, 0, TAU, 64, LIGHT, 1)
		if highlight_target.is_valid():
			var monster := highlight_target.call(to_global(pointer)) as Monster
			if monster:
				var mark := to_local(monster.global_position) + Vector2(0, -14)
				draw_colored_polygon(PackedVector2Array([mark + Vector2(-4,-4), mark + Vector2(4,-4), mark]), PAPER)
	else:
		draw_dashed_line(player, pointer, INK, 2, 4)
		draw_dashed_line(player, pointer, PAPER, 1, 4)
	for axis in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		draw_line(pointer + axis * 3, pointer + axis * 7, INK, 3)
		draw_line(pointer + axis * 3, pointer + axis * 7, PAPER, 1)
