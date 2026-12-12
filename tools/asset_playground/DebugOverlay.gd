extends Node2D
## Explicit collision-footprint overlay; not part of the shipped art style.
var world: Node2D

func _draw() -> void:
	if not is_instance_valid(world) or not world.show_collision:
		return
	for rect: Rect2 in world.collision_rects:
		draw_rect(rect, Color(1.0, 0.91, 0.25, 0.8), false, 1.0)
	if is_instance_valid(world.player):
		draw_circle(world.player.position + Vector2(0, 4), 5, Color(1.0, 0.91, 0.25, 0.45))
