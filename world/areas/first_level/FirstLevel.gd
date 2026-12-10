extends Area

const VILLAGE := "res://world/areas/starting_area/StartingArea.tscn"

const CLEAR_REWARD_ID := "MOSSWOOD_TRAIL_CLEAR_INJECTION"
const CLEAR_REWARD_CARD := "injection"

@onready var objective: Label = $LevelHUD/Objective
@onready var refill_button: Button = $LevelHUD/Refill
@onready var exit_zone: Area2D = $VillageExit
@onready var exit_label: Label = $VillageExit/Sign

var enemies_remaining := 0
var enemy_count := 0
var leaving := false
var refilling := false

func _ready() -> void:
	super._ready()
	var camera := player.get_node("Camera2D") as Camera2D
	camera.limit_left = -24
	camera.limit_right = 708
	camera.limit_top = -16
	camera.limit_bottom = 292
	var monsters := $Monsters.get_children()
	enemy_count = monsters.size()
	enemies_remaining = enemy_count
	for monster: Monster in monsters:
		monster.defeated.connect(_on_monster_defeated)
	player.health_changed.connect(_update_objective)
	_update_objective()

func _process(_delta: float) -> void:
	if not leaving:
		refill_button.visible = _can_refill()

func _can_refill() -> bool:
	var card_game := GlobalAccess.card_game
	return (
		not refilling
		and not card_game.pile_busy
		and card_game.hand.hand_enabled
		and card_game.hand.get_size() == 0
		and not card_game.get_discard_pile_contents().is_empty()
	)

func _on_refill_pressed() -> void:
	if leaving or not _can_refill():
		return
	refilling = true
	refill_button.hide()
	await GlobalAccess.card_game.reshuffle()
	refilling = false

func _on_monster_defeated() -> void:
	enemies_remaining -= 1
	_update_objective()
	if enemies_remaining == 0:
		_award_clear_reward()
		exit_label.text = "Village open"
		exit_label.modulate = Color(0.85, 1, 0.70)
		if exit_zone.overlaps_body(player):
			_leave_for_village.call_deferred()

func _award_clear_reward() -> void:
	if GlobalState.treasure_chest_data.has_been_found(CLEAR_REWARD_ID):
		return
	GlobalState.treasure_chest_data.mark_as_found(CLEAR_REWARD_ID)
	GlobalState.trunk_data.add(CLEAR_REWARD_CARD)
	GlobalAccess.card_game.add_to_live_deck(CLEAR_REWARD_CARD)
	GlobalAccess.card_game.show_status("Trail reward: %s!" % CardDictionary.get_card_name(CLEAR_REWARD_CARD))

func _update_objective() -> void:
	var goal := "Blobs left %d" % enemies_remaining
	if enemies_remaining == 0:
		goal = "Trail clear. Head east to the village."
	objective.text = "Mosswood Trail   Health %d\n%s" % [player.health, goal]
	if enemies_remaining == enemy_count:
		objective.text += "\nDrag a card out, then aim."

func _on_exit_body_entered(body: Node2D) -> void:
	if body == player:
		_leave_for_village.call_deferred()

func _leave_for_village() -> void:
	if leaving or enemies_remaining > 0 or player.current_state == Player.PlayerState.DEAD:
		return
	leaving = true
	refill_button.hide()
	GlobalSignals.transition_to.emit(load(VILLAGE), "village_to_trail")
