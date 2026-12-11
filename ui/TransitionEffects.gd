class_name TransitionEffects extends CanvasLayer

signal effect_finished

enum Effect { DIM_OUT, DIM_IN }

@onready var animation_player : AnimationPlayer = $AnimationPlayer as AnimationPlayer;

func play(effect: Effect, speed := 1.0) -> void:
	match (effect):
		Effect.DIM_OUT:
			animation_player.play("dim_out", -1, speed)
		Effect.DIM_IN:
			animation_player.play("dim_in", -1, speed)

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	effect_finished.emit();
