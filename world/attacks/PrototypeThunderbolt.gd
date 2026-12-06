extends Node2D

const RADIUS := 100.0
const WINDUP := 0.65
const Lightning := preload("res://world/attacks/LightningStrike.gd")

var elapsed := 0.0

func _ready() -> void:
	z_index = 9

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()
	if elapsed < WINDUP:
		return
	set_process(false)
	var world := get_parent()
	var flash := Lightning.new()
	flash.position = position
	flash.pulse_radius = RADIUS
	world.add_child(flash)
	for child in world.get_node("Monsters").get_children():
		var monster := child as Monster
		if monster and not monster.is_queued_for_deletion() and global_position.distance_squared_to(monster.global_position) <= RADIUS * RADIUS:
			monster.deal_damage(monster.health)
	queue_free()

func _draw() -> void:
	var progress := clampf(elapsed / WINDUP, 0.0, 1.0)
	draw_circle(Vector2.ZERO, RADIUS, Color(0.35, 0.26, 0.8, 0.12))
	draw_arc(Vector2.ZERO, RADIUS, 0.0, TAU, 64, Color(0.72, 0.83, 1.0, 0.5 + 0.5 * progress), 2.0)
	draw_arc(Vector2.ZERO, RADIUS - 5.0, -PI / 2.0, -PI / 2.0 + TAU * progress, 64, Color(0.75, 0.93, 1.0), 2.0)
