class_name TrunkCollection extends CardCollection

func _get_all_cards_and_counts() -> Dictionary:
	return GlobalState.trunk_data.get_all_cards_and_counts();
