class_name DiscardPile extends Node2D

@onready var contents : Node = $Contents;


func add_card(card: Card, start_global_pos: Vector2) -> void:
	card.resting_position = Vector2.ZERO
	contents.add_child(card)
	card.scale = Vector2.ONE
	card.set_hand_face(false)
	card.global_position = start_global_pos
	card.move_to_local_pos(card.resting_position)

func remove(card : Card) -> void:
	contents.remove_child(card);

func remove_all() -> Array[Card]:
	var removed_cards : Array = contents.get_children();
	for c in removed_cards:
		contents.remove_child(c);
	return removed_cards;
