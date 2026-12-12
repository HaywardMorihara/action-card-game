class_name Hand extends Area2D

signal card_played(card : Card)

@onready var collision_shape : CollisionShape2D = $CollisionShape2D
@onready var contents : Node = $Contents;

var animation_speed : float = 0.1
var hover_displacement : float = 20.0

var resting_position : Vector2

var hovered_card : Card;
var hover_queue : Array[Card] = [];
var mouse_in_hand := false
var hover_tween: Tween
var hand_enabled := true

const DRAG_THRESHOLD := 8.0
const INSPECTION_LIFT := Vector2(0, -43)
var touch_mode := false
var touch_finger := -1
var touch_card: Card
var inspected_card: Card
var touch_origin := Vector2.ZERO
var dragging := false

func _ready() -> void:
	resting_position = position;
	GlobalCardGame.disable_hand.connect(disable);
	GlobalCardGame.enable_hand.connect(enable);
	GlobalCardGame.mouse_entered_card.connect(_mouse_entered);
	GlobalCardGame.mouse_exited_card.connect(_mouse_exited);

func get_size() -> int:
	return contents.get_child_count();

func add_card(card : Card, start_global_pos : Vector2):
	contents.add_child(card);
	card.global_position = start_global_pos;
	if not card.played.is_connected(_on_card_played):
		card.played.connect(_on_card_played);
	_rebalance();

func remove(card : Card):
	_forget_card(card)
	contents.remove_child(card)
	_rebalance()

func take_cards() -> Array[Card]:
	cancel_touch()
	var cards: Array[Card] = []
	for card: Card in contents.get_children():
		_forget_card(card)
		contents.remove_child(card)
		cards.append(card)
	return cards

func restore_card(card: Card) -> void:
	if card.get_parent() == contents:
		_forget_card(card)
		_return_card(card)

func _forget_card(card: Card) -> void:
	if hovered_card == card:
		hovered_card = null
	if inspected_card == card:
		inspected_card = null
	hover_queue.erase(card)
	card.is_hovered_over = false
	card.card_description_label.hide()

func remove_random(count : int) -> Array[Card]:
	# TODO
	return []

func remove_all() -> Array[Card]:
	# TODO
	return []
	
func disable() -> void:
	hand_enabled = false
	cancel_touch()
	collision_shape.disabled = true
	for card: Card in contents.get_children():
		if card.is_card_selected:
			card.cancel_mouse_drag()
		card.disable_hover()

func enable() -> void:
	hand_enabled = true
	collision_shape.disabled = false;
	for c in contents.get_children():
		c.enable_hover();

func _rebalance():
	var hand_width = collision_shape.shape.get_size().x;
	var cards_in_hand = contents.get_children();
	var num_cards_in_hand = cards_in_hand.size();
	for i in range(num_cards_in_hand):
		var new_pos = self.global_position;
		var x_diff = - (hand_width / 2) + (hand_width / (num_cards_in_hand + 1)) * (i + 1);
		new_pos.x += x_diff;
		cards_in_hand[i].resting_position = Vector2(x_diff, 0);
		# Keep the description between the discard and draw piles, even for outer cards.
		var label: Label = cards_in_hand[i].card_description_label
		var left: float = -hand_width / 2.0 - x_diff
		label.position.x = roundf(clampf(-label.size.x / 2, left, left + hand_width - label.size.x))
		if cards_in_hand[i] == touch_card and dragging:
			continue
		if cards_in_hand[i] == inspected_card:
			cards_in_hand[i].position = cards_in_hand[i].resting_position + INSPECTION_LIFT
		else:
			cards_in_hand[i].move_to_global_pos(new_pos);

func _mouse_entered(card : Card):
	if touch_mode or not hand_enabled or card.get_parent() != contents:
		return
	if not hovered_card:
		hovered_card = card;
		hovered_card.hover();
	else:
		if card.get_index() > hovered_card.get_index():
			hovered_card.unhover();
			hover_queue.push_front(hovered_card);
			hovered_card = card;
			hovered_card.hover();
		else:
			hover_queue.push_back(card);
	
func _mouse_exited(card : Card):
	if touch_mode or card.get_parent() != contents:
		return
	if card == hovered_card:
		hovered_card.unhover();
		hovered_card = null;
		var next_card_to_hover = hover_queue.pop_front();
		if next_card_to_hover:
			hovered_card = next_card_to_hover;
			hovered_card.hover();
	else:
		var index = hover_queue.find(card);
		if index >= 0:
			hover_queue.remove_at(index);

# TODO Remove
func _input(event):
	if event.is_action_pressed("ui_select"):
		var children = contents.get_children();
		if len(children) == 0:
			return;
		children[0].play();

func _on_mouse_entered() -> void:
	if touch_mode or not hand_enabled or mouse_in_hand:
		return
	mouse_in_hand = true
	GlobalCardGame.hand_hovered_change.emit(true)
	_move_hand(resting_position - Vector2(0, hover_displacement))

func _on_mouse_exited() -> void:
	if not mouse_in_hand:
		return
	mouse_in_hand = false
	GlobalCardGame.hand_hovered_change.emit(false)
	_move_hand(resting_position)

func _move_hand(target: Vector2) -> void:
	if hover_tween:
		hover_tween.kill()
	hover_tween = create_tween()
	hover_tween.tween_property(self, "position", target, animation_speed)

func set_touch_mode(enabled: bool) -> void:
	if touch_mode == enabled:
		return
	touch_mode = enabled
	if not enabled:
		cancel_touch()
		return
	_on_mouse_exited()
	if hovered_card:
		hovered_card.unhover()
	hovered_card = null
	hover_queue.clear()
	for card: Card in contents.get_children():
		if card.is_card_selected:
			card.cancel_mouse_drag()

func can_start_touch(viewport_position: Vector2) -> bool:
	return hand_enabled and _card_at(viewport_position) != null

func handle_touch(event: InputEvent) -> bool:
	if not hand_enabled:
		return false
	if event is InputEventScreenTouch:
		if event.index == touch_finger and not event.pressed:
			_finish_touch(event.position, event.canceled)
			return true
		if event.pressed and touch_finger == -1:
			var card := _card_at(event.position)
			if not card:
				_clear_inspection()
				return false
			touch_finger = event.index
			touch_card = card
			touch_origin = event.position
			return true
	elif event is InputEventScreenDrag and event.index == touch_finger:
		if not dragging and event.position.distance_to(touch_origin) >= DRAG_THRESHOLD:
			_clear_inspection()
			dragging = true
			touch_card.set_drag_preview(true)
			touch_card.z_index = 2
		if dragging:
			touch_card.global_position = get_canvas_transform().affine_inverse() * event.position
		return true
	return false

func cancel_touch() -> void:
	if is_instance_valid(touch_card) and dragging:
		touch_card.set_drag_preview(false)
		_return_card(touch_card)
	touch_card = null
	touch_finger = -1
	dragging = false
	_clear_inspection()

func _finish_touch(viewport_position: Vector2, canceled: bool) -> void:
	var card := touch_card
	var was_dragging := dragging
	touch_card = null
	touch_finger = -1
	dragging = false
	if not is_instance_valid(card) or card.get_parent() != contents:
		return
	card.set_drag_preview(false)
	if canceled:
		_return_card(card)
		_clear_inspection()
	elif not was_dragging:
		_clear_inspection()
		inspected_card = card
		card.z_index = 1
		card.position = card.resting_position + INSPECTION_LIFT
		card.card_description_label.show()
	elif _is_play_position(viewport_position):
		card.z_index = 0
		card.global_position = get_canvas_transform().affine_inverse() * viewport_position
		card.play()
	else:
		_return_card(card)

func _card_at(viewport_position: Vector2) -> Card:
	if is_instance_valid(inspected_card) and _hits_card(inspected_card, viewport_position):
		return inspected_card
	for index in range(contents.get_child_count() - 1, -1, -1):
		var card := contents.get_child(index) as Card
		if card.position.is_equal_approx(card.resting_position) and _hits_card(card, viewport_position):
			return card
	return null

func _hits_card(card: Card, viewport_position: Vector2) -> bool:
	var hitbox := card.collision_shape
	var point := hitbox.get_global_transform_with_canvas().affine_inverse() * viewport_position
	return hitbox.shape.get_rect().has_point(point)

func _is_play_position(viewport_position: Vector2) -> bool:
	if not get_viewport_rect().has_point(viewport_position):
		return false
	var point := to_local(get_canvas_transform().affine_inverse() * viewport_position)
	var hand_top := collision_shape.position.y + collision_shape.shape.get_rect().position.y
	return point.y < hand_top

func _clear_inspection() -> void:
	if is_instance_valid(inspected_card):
		_return_card(inspected_card)
	inspected_card = null

func _return_card(card: Card) -> void:
	card.stop_moving()
	card.z_index = 0
	card.card_description_label.hide()
	card.position = card.resting_position

func _on_card_played(card : Card) -> void:
	remove(card)
	card_played.emit(card)
