extends Area

const VILLAGE := "res://world/areas/starting_area/StartingArea.tscn"

@onready var objective: Label = $LevelHUD/%Objective
@onready var hearts: TextureProgressBar = $LevelHUD/%Hearts
@onready var refill_button: Button = $LevelHUD/Refill
@onready var exit_label: Label = $VillageExit/Sign
@onready var gate: Sprite2D = $VillageExit/Gate
@onready var rail: CollisionShape2D = $VillageExit/Rail/CollisionShape2D

var at_gate := false
var enemies_remaining := 0
var leaving := false
var refilling := false

func _ready() -> void:
	super._ready()
	var camera := player.get_node("Camera2D") as Camera2D
	camera.limit_left = -24
	camera.limit_right = 708
	camera.limit_top = -16
	camera.limit_bottom = 345
	var monsters := $Monsters.get_children()
	enemies_remaining = monsters.size()
	hearts.max_value = player.health
	refill_button.pressed.connect(_on_refill_pressed)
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
		rail.set_deferred("disabled", true)
		var opening := create_tween()
		opening.tween_property(gate, "frame", gate.hframes - 1, 0.4).set_trans(Tween.TRANS_SINE)
		exit_label.text = "Village east"
		exit_label.modulate = Color(0.85, 1, 0.70)
		await opening.finished
		$VillageExit/OpenChime.play()
		if at_gate:
			_leave_for_village.call_deferred()

func _update_objective() -> void:
	hearts.value = player.health
	if enemies_remaining == 0:
		objective.text = "Trail clear!  Village lies east"
	elif at_gate:
		objective.text = "Clear the blobs to open the gate"
	elif enemies_remaining == 1:
		objective.text = "1 blob"
	else:
		objective.text = "%d blobs" % enemies_remaining

func _on_exit_body_entered(body: Node2D) -> void:
	if body == player:
		at_gate = true
		_update_objective()
		_leave_for_village.call_deferred()

func _on_exit_body_exited(body: Node2D) -> void:
	if body == player:
		at_gate = false
		_update_objective()

func _leave_for_village() -> void:
	if leaving or enemies_remaining > 0 or player.current_state == Player.PlayerState.DEAD:
		return
	leaving = true
	refill_button.hide()
	GlobalSignals.transition_to.emit(load(VILLAGE), "village_to_trail")
