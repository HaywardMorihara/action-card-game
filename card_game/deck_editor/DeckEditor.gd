extends Control

const HOLD_MSEC := 350
const SCROLL_THRESHOLD := 8.0

@onready var transition_effects: TransitionEffects = $TransitionEffects
@onready var trunk: TrunkCollection = $HSplitContainer/TrunkCollection
@onready var deck: DeckCollection = $HSplitContainer/DeckCollection

var accepting_input := false
var touch_finger := -1
var touch_origin := Vector2.ZERO
var hold_started := 0
var held_option: CardOption
var preview: TextureRect

func _ready() -> void:
	trunk.transfer_requested.connect(_transfer.bind(trunk))
	deck.transfer_requested.connect(_transfer.bind(deck))
	transition_effects.visible = true
	transition_effects.play(TransitionEffects.Effect.DIM_IN)
	await transition_effects.effect_finished
	transition_effects.visible = false
	accepting_input = true

func _input(event: InputEvent) -> void:
	if not accepting_input:
		return
	if event is InputEventMouse:
		var emulated := event.device == InputEvent.DEVICE_ID_EMULATION
		trunk.touch_input = emulated
		deck.touch_input = emulated
		if preview and emulated and event is InputEventMouseMotion:
			get_viewport().set_input_as_handled()
		return
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventScreenTouch:
		if event.pressed and touch_finger == -1:
			_begin_hold(event.index, event.position)
		elif not event.pressed and event.index == touch_finger:
			_finish_hold(event.position, event.canceled)
	elif event is InputEventScreenDrag and event.index == touch_finger:
		if preview:
			_position_preview(event.position)
			get_viewport().set_input_as_handled()
		elif event.position.distance_to(touch_origin) >= SCROLL_THRESHOLD:
			_cancel_hold()

func _process(_delta: float) -> void:
	if touch_finger == -1 or preview or Time.get_ticks_msec() - hold_started < HOLD_MSEC:
		return
	if not is_instance_valid(held_option):
		_cancel_hold()
		return
	preview = held_option.make_drag_preview()
	preview.z_index = 2
	add_child(preview)
	_position_preview(touch_origin)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_cancel_hold()

func _begin_hold(index: int, viewport_position: Vector2) -> void:
	var source := _collection_at(viewport_position)
	if not source:
		return
	var option := source.card_at(viewport_position)
	if not option:
		return
	touch_finger = index
	touch_origin = viewport_position
	hold_started = Time.get_ticks_msec()
	held_option = option

func _finish_hold(viewport_position: Vector2, canceled: bool) -> void:
	if preview and is_instance_valid(held_option) and not canceled:
		var destination := _collection_at(viewport_position)
		if destination:
			destination.request_transfer(held_option.collection_view, held_option.card_id)
		get_viewport().set_input_as_handled()
	_cancel_hold()

func _cancel_hold() -> void:
	if is_instance_valid(preview):
		preview.queue_free()
	preview = null
	held_option = null
	touch_finger = -1

func _position_preview(viewport_position: Vector2) -> void:
	preview.position = get_global_transform_with_canvas().affine_inverse() * viewport_position - preview.size / 2.0

func _collection_at(viewport_position: Vector2) -> CardCollection:
	if trunk.contains_point(viewport_position):
		return trunk
	if deck.contains_point(viewport_position):
		return deck
	return null

func _transfer(source: CardCollection, card_id: String, destination: CardCollection) -> void:
	if not accepting_input or source == destination or not source.has_card(card_id):
		return
	# DeckData initializes its cached total lazily.
	GlobalState.deck_data.get_total_count()
	if source == trunk and destination == deck:
		GlobalState.trunk_data.remove(card_id)
		GlobalState.deck_data.add(card_id)
	elif source == deck and destination == trunk:
		GlobalState.deck_data.remove(card_id)
		GlobalState.trunk_data.add(card_id)
	else:
		return
	source.refresh_card(card_id)
	destination.refresh_card(card_id)

func _on_done_button_pressed() -> void:
	if not accepting_input:
		return
	accepting_input = false
	_cancel_hold()
	transition_effects.visible = true
	transition_effects.play(TransitionEffects.Effect.DIM_OUT)
	await transition_effects.effect_finished
	get_tree().change_scene_to_file("res://Main.tscn")
