class_name Player extends CharacterBody2D

signal health_changed

#signal player_draw_card
#signal player_damage(amount : int)
#signal player_new_card(cardId : ActionCardGameGlobal.CardId)
#signal player_heal(amount : int)

@export var default_speed : float = 100.0;
@export var health : int = 1;
@export var damage_cooldown := 0.0

var damage_cooldown_remaining := 0.0

@onready var animation_player : AnimationPlayer = $AnimationPlayer as AnimationPlayer;
@onready var interactor : Area2D = $Interactor as Area2D;

enum PlayerState {
	ACTIVE,
	DEAD,
}

var current_state : PlayerState = PlayerState.ACTIVE
var speed: float
var speed_boost_remaining := 0.0

func boost_speed() -> void:
	speed_boost_remaining = 30.0

func _ready():
	speed = default_speed;

func _physics_process(delta):	
	if current_state == PlayerState.DEAD:
		return
	
	damage_cooldown_remaining = maxf(0.0, damage_cooldown_remaining - delta)
	var direction : Vector2 = _get_input_direction();
	_point_interactor(direction);
	speed_boost_remaining = maxf(0.0, speed_boost_remaining - delta)
	var run_multiplier := GlobalAccess.card_game.run_speed_multiplier if is_instance_valid(GlobalAccess.card_game) else 1.0
	var temporary_multiplier := 1.25 if speed_boost_remaining > 0.0 else 1.0
	velocity = direction * speed * run_multiplier * temporary_multiplier
	move_and_slide();

func _process(delta: float) -> void:
	if current_state == PlayerState.DEAD:
		return
	
	if velocity.is_zero_approx():
		if interactor.rotation_degrees == 0:
				animation_player.play("idle_down");
		if interactor.rotation_degrees == 90:
				animation_player.play("idle_left");
		if interactor.rotation_degrees == 180:
				animation_player.play("idle_up");
		if interactor.rotation_degrees == 270:
				animation_player.play("idle_right");
	else:
		if abs(velocity.x) > abs(velocity.y):
			if velocity.x > 0:
				animation_player.play("walk_right");
			else:
				animation_player.play("walk_left");
		else:
			if velocity.y > 0:
				animation_player.play("walk_down");
			else:
				animation_player.play("walk_up");

func _get_input_direction() -> Vector2:
	var keyboard_direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if not keyboard_direction.is_zero_approx():
		return keyboard_direction
	return GlobalAccess.touch_movement

func damage(amount : int) -> void:
	if current_state == PlayerState.DEAD or damage_cooldown_remaining > 0.0:
		return
	health = maxi(0, health - amount)
	damage_cooldown_remaining = damage_cooldown
	health_changed.emit()
	if health <= 0:
		_player_dies();

func _point_interactor(direction : Vector2) -> void:
	if abs(direction.x) > abs(direction.y):
		if direction.x > 0:
			interactor.rotation_degrees = 270;
		else:
			interactor.rotation_degrees = 90;
	elif abs(direction.x) < abs(direction.y):
		if direction.y > 0:
			interactor.rotation_degrees = 0;
		else:
			interactor.rotation_degrees = 180;

func _player_dies() -> void:
	GlobalCardGame.disable_hand.emit();
	_set_player_state(PlayerState.DEAD);
	animation_player.play("death");
	await animation_player.animation_finished;
	GlobalSignals.player_lost.emit();

func _set_player_state(next_state : PlayerState) -> void:
	match next_state:
		PlayerState.ACTIVE:
			set_process_input(true);
			set_physics_process(true);
		PlayerState.DEAD:
			set_process_input(false);
			set_physics_process(false);
	current_state = next_state;

#func _process(delta):
#	if $Label.visible:
#		$Label.text = str(round($SpeedBostTimer.time_left))

#func _on_speed_bost_timer_timeout():
#	speed = default_speed
#	$Label.visible = false

#func pickup(pickup):
#	if pickup.is_in_group("DrawPickup"):
#		player_draw_card.emit()
#	elif pickup.is_in_group("NewCardPickup"):
#		player_new_card.emit(pickup.cardId)
#	elif pickup.is_in_group("HealPickup"):
#		player_heal.emit(1)

#func damage(amount : int):
#	$EnemyContactSFX.play()
#	player_damage.emit(amount)
#	get_tree().paused = true
#	$HitFrameTimer.start()

#func change_speed(amount : float, time_limit = null):
#	speed += amount
#	if time_limit:
#		$Label.visible = true
#		$SpeedBostTimer.start(time_limit)
#	$SpeedBoostSFX.play()
#	if velocity != Vector2.ZERO:
#		$SpeedBoostParticles.direction = -velocity
#	else:
#		$SpeedBoostParticles.direction = Vector2(0,-1)
#	$SpeedBoostParticles.emitting = true
