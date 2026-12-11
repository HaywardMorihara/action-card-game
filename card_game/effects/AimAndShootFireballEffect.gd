class_name AimAndShootFireballEffect extends PointAndClickEffect

func get_description() -> String:
	return "Summons a fireball and shoots based on the player's aim"

func cast_at(target: Vector2) -> void:
	var fireball := CreateFireballEffect.new()
	fireball.target = target
	fireball.next_effect = next_effect
	fireball.execute(GlobalAccess.world)
