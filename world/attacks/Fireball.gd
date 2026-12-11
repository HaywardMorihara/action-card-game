class_name Fireball extends CharacterBody2D

@export var speed := 900.0
@export var damage := 1

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation: AnimationPlayer = $AnimationPlayer

var target: Vector2

func _ready() -> void:
	var direction := Vector2.from_angle(global_position.angle_to_point(target))
	sprite.rotation = direction.angle()
	velocity = direction * speed
	animation.play("flying")

func _physics_process(delta: float) -> void:
	var collision := move_and_collide(velocity * delta)
	if not collision:
		return

	set_physics_process(false)
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	var monster := collision.get_collider() as Monster
	if monster:
		monster.deal_damage(damage)
	# Hold the impact at the surface so even a close cast has a visible end.
	animation.play("exploding")
	await animation.animation_finished
	queue_free()

func _on_screen_exited() -> void:
	queue_free()
