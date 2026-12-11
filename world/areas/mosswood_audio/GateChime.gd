extends AudioStreamPlayer2D

@onready var approach: Area2D = $Approach
@onready var breeze: Timer = $Breeze

func _on_approach_body_entered(_body: Node2D) -> void:
	if breeze.is_stopped():
		_ring()

func _on_breeze_timeout() -> void:
	if approach.has_overlapping_bodies():
		_ring()

func _ring() -> void:
	pitch_scale = randf_range(0.96, 1.04)
	play()
	breeze.start(randf_range(9.0, 15.0))
