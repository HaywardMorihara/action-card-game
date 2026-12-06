class_name PointAndClickEffect extends CardEffect

var AimerScene := preload("res://ui/Aimer.tscn");

func get_description() -> String:
	return "Allows the player to aim and designate a target"

func execute(world : Area):
	GlobalCardGame.disable_hand.emit();
	var aimer : Aimer = AimerScene.instantiate() as Aimer;
	world.add_child(aimer);
	# Keep this effect alive until the player chooses a target or the aimer is removed.
	var effect := self
	aimer.aim_finished.connect(func(target: Vector2): effect._on_aimer_finished(target), CONNECT_ONE_SHOT)

func _on_aimer_finished(target : Vector2):
	GlobalCardGame.enable_hand.emit();
	if next_effect:
		next_effect.target = target;
		GlobalCardGame.execute.emit(next_effect.execute);
