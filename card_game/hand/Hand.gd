class_name Hand extends Node2D

signal card_played(card: Card, start_position: Vector2)
signal inspection_changed(card: Card)

const CARD_STEP := 43.0
const CARD_SCALE := Vector2(0.59, 0.59)
const CARD_SLOT := Rect2(-21, -24, 42, 43)
const DRAG_THRESHOLD := 5.0

@onready var contents: Node2D = $Contents

var hand_enabled := true
var touch_mode := false
var touch_finger := -1
var inspected_card: Card
var held_card: Card
var press_origin := Vector2.ZERO
var dragging := false

func _ready() -> void:
	GlobalCardGame.disable_hand.connect(disable)
	GlobalCardGame.enable_hand.connect(enable)

func get_size() -> int:
	return contents.get_child_count()

func add_card(card: Card, start_global_pos: Vector2) -> void:
	contents.add_child(card)
	card.set_hand_face(true)
	card.scale = CARD_SCALE
	card.global_position = start_global_pos
	if not card.played.is_connected(_on_card_played):
		card.played.connect(_on_card_played)
	_rebalance()

func remove(card: Card) -> void:
	if held_card == card or inspected_card == card:
		cancel_touch()
	contents.remove_child(card)
	_rebalance()

func take_cards() -> Array[Card]:
	cancel_touch()
	var cards: Array[Card] = []
	for card: Card in contents.get_children():
		contents.remove_child(card)
		cards.append(card)
	return cards

func restore_card(card: Card) -> void:
	if card.get_parent() == contents:
		card.stop_moving()
		card.scale = CARD_SCALE
		card.z_index = 0
		card.position = card.resting_position

func disable() -> void:
	hand_enabled = false
	cancel_touch()

func enable() -> void:
	hand_enabled = true

func _rebalance() -> void:
	var count := get_size()
	for card: Card in contents.get_children():
		card.resting_position = Vector2((card.get_index() - (count - 1) * 0.5) * CARD_STEP, 0)
		if card != held_card:
			card.move_to_local_pos(card.resting_position)

func _card_at(viewport_position: Vector2) -> Card:
	var local_point := get_global_transform_with_canvas().affine_inverse() * viewport_position
	for card: Card in contents.get_children():
		if CARD_SLOT.has_point(local_point - card.resting_position):
			return card
	return null

func _inspect(card: Card) -> void:
	if inspected_card == card:
		return
	var was_open := inspected_card != null
	if inspected_card and inspected_card != held_card:
		restore_card(inspected_card)
	inspected_card = card
	if card:
		card.stop_moving()
		card.position = card.resting_position + Vector2.UP * 3
		card.z_index = 1
	inspection_changed.emit(card)
	if was_open != (card != null):
		GlobalCardGame.hand_hovered_change.emit(card != null)

func set_touch_mode(enabled: bool) -> void:
	if touch_mode != enabled:
		cancel_touch()
		touch_mode = enabled

func can_start_touch(viewport_position: Vector2) -> bool:
	return hand_enabled and _card_at(viewport_position) != null

func handle_mouse(event: InputEventMouse) -> bool:
	if not hand_enabled:
		return false
	if event is InputEventMouseMotion:
		if held_card:
			_move_held(event.position)
			return true
		_inspect(_card_at(event.position))
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			return _press(event.position)
		if held_card:
			_release(event.position, event.canceled)
			return true
	return false

func handle_touch(event: InputEvent) -> bool:
	if not hand_enabled:
		return false
	if event is InputEventScreenTouch:
		if event.pressed and touch_finger == -1:
			if _press(event.position):
				touch_finger = event.index
				return true
		elif not event.pressed and event.index == touch_finger:
			touch_finger = -1
			_release(event.position, event.canceled)
			return true
	elif event is InputEventScreenDrag and event.index == touch_finger:
		_move_held(event.position)
		return true
	return false

func _press(point: Vector2) -> bool:
	var card := _card_at(point)
	_inspect(card)
	if not card:
		return false
	held_card = card
	press_origin = point
	dragging = false
	return true

func _move_held(point: Vector2) -> void:
	if not dragging and point.distance_to(press_origin) < DRAG_THRESHOLD:
		return
	dragging = true
	held_card.global_position = get_canvas_transform().affine_inverse() * point
	held_card.z_index = 2
	inspection_changed.emit(null)

func _release(point: Vector2, canceled: bool) -> void:
	var card := held_card
	var above_hand := get_global_transform_with_canvas().affine_inverse() * point
	var play := (
		dragging and not canceled
		and get_viewport_rect().has_point(point)
		and above_hand.y < CARD_SLOT.position.y - 2
	)
	var keep_inspecting := not canceled and not dragging
	held_card = null
	dragging = false
	if keep_inspecting:
		return
	_inspect(null)
	restore_card(card)
	if play:
		card.play()

func cancel_touch() -> void:
	if held_card:
		restore_card(held_card)
	held_card = null
	touch_finger = -1
	dragging = false
	_inspect(null)

func _on_card_played(card: Card) -> void:
	var start_position := card.global_position
	remove(card)
	card_played.emit(card, start_position)
