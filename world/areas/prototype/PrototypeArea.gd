extends Area

@onready var objective: Label = $HUD/Objective
@onready var draw_button: Button = $HUD/Draw
var remaining := 0

func _ready() -> void:
	super._ready()
	var camera := player.get_node("Camera2D") as Camera2D
	camera.limit_left = -1810
	camera.limit_right = 2250
	camera.limit_top = -1030
	camera.limit_bottom = 880
	for monster: Monster in $Monsters.get_children():
		remaining += 1
		monster.defeated.connect(_on_monster_defeated)
	player.health_changed.connect(_update_objective)
	_update_objective()

func _process(_delta: float) -> void:
	var game := GlobalAccess.card_game
	draw_button.visible = player.current_state != Player.PlayerState.DEAD and game.hand.hand_enabled
	var refill := _can_refill(game)
	draw_button.text = "Refill hand" if refill else "Draw card"
	draw_button.disabled = not (refill or game.can_draw())

func _can_refill(game: CardGame) -> bool:
	return not game.pile_busy and game.deck.contents.is_empty() and game.hand.get_size() == 0 and not game.get_discard_pile_contents().is_empty()

func _on_draw_pressed() -> void:
	var game := GlobalAccess.card_game
	if _can_refill(game):
		game.reshuffle()
	elif game.can_draw():
		game.draw_cards(1)

func _on_monster_defeated() -> void:
	remaining -= 1
	_update_objective()

func _update_objective() -> void:
	var goal := "Blobs left %d" % remaining if remaining else "Routes cleared"
	objective.text = "Grassland Ruins   Health %d\n%s" % [player.health, goal]
