class_name CardGame extends Node2D

signal selection_active_changed(active: bool)

const AimerScene := preload("res://ui/Aimer.tscn")
var aimer: Aimer
var pending_card: Card
var cast_callback: Callable

@export var starting_hand_size := 5
@export var max_hand_size := 7

@onready var deck: Deck = $Deck
@onready var hand: Hand = $Hand
@onready var discard_pile: DiscardPile = $DiscardPile

var pile_busy := false
var selection: Control
var selection_callback: Callable
var status: Label
var overlay: CanvasLayer
var status_tween: Tween
var run_speed_multiplier := 1.0

func _ready() -> void:
	GlobalAccess.card_game = self
	GlobalCardGame.draw_cards.connect(draw_cards)
	GlobalCardGame.reshuffle.connect(reshuffle)
	GlobalCardGame.disable_hand.connect(_interrupt_card_input)
	hand.inspection_changed.connect(_show_inspection)
	overlay = CanvasLayer.new()
	overlay.layer = 10
	add_child(overlay)
	status = Label.new()
	overlay.add_child(status)
	status.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	status.offset_top = -105
	status.offset_bottom = -82
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status.add_theme_color_override("font_shadow_color", Color.BLACK)
	status.add_theme_constant_override("shadow_offset_x", 1)
	status.add_theme_constant_override("shadow_offset_y", 1)
	status.hide()
	pile_busy = true
	await deck.shuffle()
	await _draw_cards(starting_hand_size)
	pile_busy = false

func _process(_delta: float) -> void:
	$Tray/DiscardCount.text = "Discard\n%d" % discard_pile.contents.get_child_count()
	$Tray/DrawCount.text = "Draw\n%d" % deck.contents.size()

func set_touch_mode(enabled: bool) -> void:
	hand.set_touch_mode(enabled)
	$Tray/ReadHint/Label.text = "Tap a card to read" if enabled else "Hover a card to read"

func _show_inspection(card: Card) -> void:
	$Detail.visible = card != null
	if card:
		_place_inspector()
		$Tray/ReadHint.hide()
		$Detail/Art.texture = card.card_image.texture
		$Detail/Name.text = card.card_name
		$Detail/Effect.text = card.card_description
		$Detail/Hint.text = "Drag up to aim" if card.effect is PointAndClickEffect else "Drag up to play"

func _place_inspector() -> void:
	var detail := $Detail as Panel
	var tray := $Tray as ColorRect
	var lower := Vector2((tray.size.x - detail.size.x) * 0.5, tray.position.y - detail.size.y - 1)
	var upper := Vector2(tray.size.x - detail.size.x - 5, 30)
	var lower_cover := _field_obstruction(Rect2(lower, detail.size))
	var upper_cover := _field_obstruction(Rect2(upper, detail.size))
	detail.position = upper if upper_cover < lower_cover else lower

func _field_obstruction(panel: Rect2) -> float:
	# Leave room for the character silhouette, a blob's tell and its landing mark.
	var bounds := panel.grow(20)
	var to_tray := get_global_transform_with_canvas().affine_inverse()
	var world := GlobalAccess.world
	var player := to_tray * world.player.get_global_transform_with_canvas().origin
	if bounds.has_point(player):
		return INF
	var cost := 0.0
	for foe: Node2D in world.get_node("Monsters").get_children():
		var point := to_tray * foe.get_global_transform_with_canvas().origin
		if bounds.has_point(point):
			cost += 1.0 + maxf(0.0, 1.0 - point.distance_to(player) / 120.0)
	return cost

func can_draw() -> bool:
	return not pile_busy and not aimer and not selection and _has_draw_room()

func _has_draw_room() -> bool:
	return not deck.contents.is_empty() and hand.get_size() < max_hand_size

func draw_cards(count: int) -> void:
	if pile_busy or aimer or selection:
		return
	pile_busy = true
	await _draw_cards(count)
	pile_busy = false

func _draw_cards(count: int) -> void:
	for i in count:
		if not _has_draw_room():
			break
		var card := deck.draw_card()
		hand.add_card(card, deck.global_position)
		await card.move_finished

func reshuffle() -> void:
	if pile_busy or aimer or selection:
		return
	pile_busy = true
	_return_hand_to_deck()
	for child in discard_pile.contents.get_children():
		var card := child as Card
		discard_pile.remove(card)
		deck.add_to_bottom(card)
	await deck.shuffle()
	await _draw_cards(starting_hand_size)
	pile_busy = false

func regroup() -> void:
	pile_busy = true
	_return_hand_to_deck()
	await deck.shuffle()
	await _draw_cards(starting_hand_size)
	pile_busy = false

func _return_hand_to_deck() -> void:
	for card in hand.take_cards():
		deck.add_to_bottom(card)

func discard_hand() -> void:
	for card in hand.take_cards():
		discard_pile.add_card(card, hand.global_position)

func discard_from_top_of_deck(count: int) -> void:
	for i in mini(count, deck.contents.size()):
		discard_pile.add_card(deck.draw_card(), deck.global_position)

func recover_oldest(count: int) -> void:
	pile_busy = true
	for i in mini(count, discard_pile.contents.get_child_count()):
		var card := discard_pile.contents.get_child(0) as Card
		discard_pile.remove(card)
		deck.add_to_bottom(card)
	await deck.shuffle()
	pile_busy = false

func get_discard_pile_contents() -> Array[Node]:
	return discard_pile.contents.get_children()

func add_to_live_deck(card_id: String) -> void:
	deck.add_to_bottom(CardDictionary.create_card(card_id))

func play_card(card: Card) -> void:
	if pile_busy or aimer or selection or not hand.hand_enabled or card.get_parent() != hand.contents:
		hand.restore_card(card)
		return
	card.effect.request_play(card, self)

func begin_aim(card: Card, callback: Callable, radius := 0.0, highlight := Callable()) -> void:
	hand.restore_card(card)
	GlobalCardGame.disable_hand.emit()
	pending_card = card
	cast_callback = callback
	aimer = AimerScene.instantiate()
	aimer.configure(card, radius, highlight, hand.touch_mode)
	aimer.aim_finished.connect(_confirm_aim)
	aimer.canceled.connect(cancel_aim)
	GlobalAccess.world.add_child(aimer)
	hide()
	status.hide()
	selection_active_changed.emit(true)

func _confirm_aim(target: Vector2) -> void:
	if not aimer:
		return
	var card := pending_card
	var callback := cast_callback
	cancel_aim()
	if is_instance_valid(card) and card.get_parent() == hand.contents:
		commit_card(card)
		callback.call(target)

func cancel_aim() -> void:
	if not aimer:
		return
	_close_aim()
	GlobalCardGame.enable_hand.emit()

func _close_aim() -> void:
	aimer.set_process_unhandled_input(false)
	aimer.queue_free()
	aimer = null
	pending_card = null
	cast_callback = Callable()
	show()
	selection_active_changed.emit(false)

func _interrupt_card_input() -> void:
	if aimer:
		_close_aim()
	cancel_selection()

func commit_card(card: Card) -> void:
	card.played.emit(card)

func remove_from_play(card: Card) -> void:
	hand.remove(card)
	card.queue_free()

func choose_card(prompt: String, choices: Array[Card], callback: Callable) -> void:
	selection_callback = callback
	hand.cancel_touch()
	selection = Control.new()
	overlay.add_child(selection)
	selection.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.07, 0.11, 0.83)
	selection.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	selection.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := VBoxContainer.new()
	center.add_child(panel)
	var title := Label.new()
	title.text = prompt
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(title)
	for candidate in choices:
		var button := Button.new()
		button.text = candidate.card_name
		button.custom_minimum_size = Vector2(200, 26)
		button.pressed.connect(_resolve_selection.bind(candidate))
		panel.add_child(button)
	var cancel := Button.new()
	cancel.text = "Cancel"
	cancel.custom_minimum_size = Vector2(200, 26)
	cancel.pressed.connect(cancel_selection)
	panel.add_child(cancel)
	selection_active_changed.emit(true)

func _resolve_selection(card: Card) -> void:
	if not selection:
		return
	var callback := selection_callback
	cancel_selection()
	if is_instance_valid(card) and card.get_parent() == hand.contents:
		callback.call(card)

func cancel_selection() -> void:
	if not selection:
		return
	selection.hide()
	selection.queue_free()
	selection = null
	selection_callback = Callable()
	selection_active_changed.emit(false)

func show_status(message: String) -> void:
	if status_tween:
		status_tween.kill()
	status.text = message
	status.show()
	status_tween = create_tween()
	status_tween.tween_interval(2.4)
	status_tween.tween_callback(status.hide)

func _on_hand_card_played(card: Card, start_position: Vector2) -> void:
	discard_pile.add_card(card, start_position)
