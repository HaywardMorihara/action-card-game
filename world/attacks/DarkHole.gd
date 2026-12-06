extends Node2D

const PULL_RADIUS := 117.0
const CORE_RADIUS := 25.0
const LIFETIME := 10.0
const PULL_SPEED := 200.0

var elapsed := 0.0

func _physics_process(delta: float) -> void:
	elapsed += delta
	if elapsed >= LIFETIME:
		queue_free()
		return
	for child in get_parent().get_node("Monsters").get_children():
		var monster := child as Monster
		if not monster or monster.is_queued_for_deletion():
			continue
		var distance := monster.global_position.distance_to(global_position)
		if distance <= CORE_RADIUS:
			monster.deal_damage(monster.health)
		elif distance <= PULL_RADIUS:
			var speed := lerpf(PULL_SPEED, PULL_SPEED * 0.3, distance / PULL_RADIUS)
			monster.pull_velocity += monster.global_position.direction_to(global_position) * speed
	queue_redraw()

func _draw() -> void:
	var opacity := minf(1.0, (LIFETIME - elapsed) * 2.0)
	draw_circle(Vector2.ZERO, PULL_RADIUS, Color(0.12, 0.06, 0.25, 0.18 * opacity))
	draw_arc(Vector2.ZERO, PULL_RADIUS, 0.0, TAU, 64, Color(0.25, 0.17, 0.43, 0.45 * opacity), 1.0)
	for arm in 4:
		var points := PackedVector2Array()
		for step in 22:
			var progress := step / 21.0
			var angle := arm * TAU / 4.0 + progress * PI - elapsed * 2.8
			points.append(Vector2.from_angle(angle) * lerpf(CORE_RADIUS, PULL_RADIUS * 0.88, progress))
		draw_polyline(points, Color(0.57, 0.33, 0.83, 0.62 * opacity), 2.0)
	draw_circle(Vector2.ZERO, CORE_RADIUS, Color(0.05, 0.03, 0.10, opacity))
	draw_arc(Vector2.ZERO, CORE_RADIUS, 0.0, TAU, 40, Color(0.7, 0.47, 0.93, opacity), 2.0)
