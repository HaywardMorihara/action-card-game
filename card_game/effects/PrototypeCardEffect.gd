extends CardEffect

const INGREDIENTS := ["mandrake_root", "dragons_blood", "belladonna"]
const Thunderbolt := preload("res://world/attacks/PrototypeThunderbolt.gd")
const DarkHole := preload("res://world/attacks/DarkHole.gd")

func request_play(card: Card, game: CardGame) -> void:
	var id := CardDictionary.get_card_id(card)
	if id == "banish" or id in INGREDIENTS:
		_choose_other(card, id, game)
		return
	if id == "thunderbolt" and game.deck.contents.is_empty():
		_reject(card, game, "Thunderbolt needs one card in the draw pile.")
		return
	var discard_count := game.get_discard_pile_contents().size()
	if id == "quick_bandage" and discard_count > 10:
		_reject(card, game, "Quick Bandage needs 10 or fewer discarded cards.")
		return

	game.commit_card(card)
	match id:
		"injection":
			game.draw_cards(2)
		"regroup":
			game.regroup()
		"berzerker":
			game.discard_hand()
			game.draw_cards(7)
		"potion":
			game.recover_oldest(mini(discard_count, 2))
		"quick_bandage":
			game.recover_oldest(discard_count)
		"fast_feet":
			GlobalAccess.world.player.boost_speed()
		"thunderbolt":
			game.discard_from_top_of_deck(1)
			_start_aiming(true)
		"dark_hole":
			game.discard_hand()
			_start_aiming(false)

func _reject(card: Card, game: CardGame, message: String) -> void:
	game.hand.restore_card(card)
	game.show_status(message)

func _start_aiming(is_thunderbolt: bool) -> void:
	var aim := PointAndClickEffect.new()
	var strike := Strike.new()
	strike.is_thunderbolt = is_thunderbolt
	aim.next_effect = strike
	aim.execute(GlobalAccess.world)

func _choose_other(card: Card, id: String, game: CardGame) -> void:
	var choices: Array[Card] = []
	for candidate: Card in game.hand.contents.get_children():
		if candidate != card and (id == "banish" or _can_mix(id, CardDictionary.get_card_id(candidate), game)):
			choices.append(candidate)
	if choices.is_empty():
		var message := "Banish needs another card in hand." if id == "banish" else "No compatible ingredient in hand."
		_reject(card, game, message)
		return

	game.hand.restore_card(card)
	var prompt := "Choose a card to banish" if id == "banish" else "Choose an ingredient to combine"
	game.choose_card(prompt, choices, _finish_selection.bind(card, id, game))

func _can_mix(first: String, second: String, game: CardGame) -> bool:
	if second == first or second not in INGREDIENTS:
		return false
	var pair := [first, second]
	return not ("mandrake_root" in pair and "belladonna" in pair) or game.deck.contents.size() <= 5

func _finish_selection(other: Card, card: Card, id: String, game: CardGame) -> void:
	if not is_instance_valid(card) or card.get_parent() != game.hand.contents:
		return
	if id == "banish":
		game.commit_card(card)
		game.remove_from_play(other)
		return

	var other_id := CardDictionary.get_card_id(other)
	if not _can_mix(id, other_id, game):
		return
	game.remove_from_play(card)
	game.remove_from_play(other)
	var pair := [id, other_id]
	if "belladonna" not in pair:
		game.run_speed_multiplier *= 1.25
		game.show_status("Movement speed increased.")
	elif "mandrake_root" in pair:
		for original in game.deck.contents.duplicate():
			game.add_to_live_deck(CardDictionary.get_card_id(original))
		game.show_status("Draw pile duplicated.")
	else:
		for i in 5:
			game.add_to_live_deck("fireball")
		game.show_status("Added 5 Fireballs to the draw pile.")

class Strike extends CardEffect:
	var is_thunderbolt := false
	var target: Vector2

	func execute(world: Area) -> void:
		var attack: Node2D
		if is_thunderbolt:
			attack = Thunderbolt.new()
		else:
			attack = DarkHole.new()
		attack.position = world.to_local(target)
		world.add_child(attack)
