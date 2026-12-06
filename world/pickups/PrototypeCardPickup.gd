extends Pickup

@export var pickup_id: String
@export var card_id: String

func _ready() -> void:
	if GlobalState.treasure_chest_data.has_been_found(pickup_id):
		queue_free()
		return
	$CardArt.texture = load(CardDictionary.get_image_path_for_card(card_id))
	$CardName.text = CardDictionary.get_card_name(card_id)

func can_be_picked_up() -> bool:
	return not GlobalState.treasure_chest_data.has_been_found(pickup_id)

func picked_up() -> void:
	GlobalState.treasure_chest_data.mark_as_found(pickup_id)
	GlobalState.trunk_data.add(card_id)
	GlobalAccess.card_game.add_to_live_deck(card_id)
	GlobalAccess.card_game.show_status("Found %s. Added to your draw pile." % CardDictionary.get_card_name(card_id))
