class_name CardCollection extends VBoxContainer

signal transfer_requested(source: CardCollection, card_id: String)

@onready var scroll_container: ScrollContainer = $ScrollContainer

@onready var card_option_container : HFlowContainer = $ScrollContainer/HFlowContainer;

@onready var card_option_scene: PackedScene = load("res://card_game/deck_editor/CardOption.tscn");

var card_id_to_card_option_node: Dictionary = {}
var touch_input := false

func _get_all_cards_and_counts() -> Dictionary:
	print("IMPLEMENT ME");
	return {}

func _ready() -> void:
	_load_contents();

func _load_contents() -> void:
	for card_id: String in _get_all_cards_and_counts():
		refresh_card(card_id)

func has_card(card_id: String) -> bool:
	return _get_all_cards_and_counts().get(card_id, 0) > 0

func refresh_card(card_id: String) -> void:
	var count: int = _get_all_cards_and_counts().get(card_id, 0)
	var option := card_id_to_card_option_node.get(card_id) as CardOption
	if count <= 0:
		if is_instance_valid(option):
			card_id_to_card_option_node.erase(card_id)
			card_option_container.remove_child(option)
			option.queue_free()
		return
	if not is_instance_valid(option):
		option = card_option_scene.instantiate() as CardOption
		option.initialize_from(card_id, count, self)
		card_id_to_card_option_node[card_id] = option
		card_option_container.add_child(option)
	else:
		option.update_count(count)

func contains_point(viewport_position: Vector2) -> bool:
	return _contains(self, viewport_position)

func card_at(viewport_position: Vector2) -> CardOption:
	if not _contains(scroll_container, viewport_position):
		return null
	for option: CardOption in card_option_container.get_children():
		if _contains(option, viewport_position):
			return option
	return null

func _contains(control: Control, viewport_position: Vector2) -> bool:
	var point := control.get_global_transform_with_canvas().affine_inverse() * viewport_position
	return Rect2(Vector2.ZERO, control.size).has_point(point)

func _can_drop_data(_pos: Vector2, data: Variant) -> bool:
	if not data is Dictionary:
		return false
	var source := data.get("source") as CardCollection
	var card_id: String = data.get("card_id", "")
	return is_instance_valid(source) and source != self and source.has_card(card_id)

func _drop_data(pos: Vector2, data: Variant) -> void:
	if _can_drop_data(pos, data):
		request_transfer(data.source, data.card_id)

func request_transfer(source: CardCollection, card_id: String) -> void:
	transfer_requested.emit(source, card_id)
