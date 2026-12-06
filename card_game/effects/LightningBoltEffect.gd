extends CardEffect

func execute(world: Area) -> void:
	var aim := PointAndClickEffect.new()
	aim.next_effect = Strike.new()
	aim.execute(world)

class Strike extends CardEffect:
	const LightningStrike := preload("res://world/attacks/LightningStrike.gd")
	const DAMAGE := 1

	var target: Vector2

	func execute(world: Area) -> void:
		var flash := LightningStrike.new()
		flash.position = world.to_local(target)
		world.add_child(flash)

		var closest: Monster
		var closest_distance := LightningStrike.HIT_RADIUS * LightningStrike.HIT_RADIUS
		for child in world.get_node("Monsters").get_children():
			var monster := child as Monster
			if not monster or monster.health <= 0 or monster.is_queued_for_deletion():
				continue
			var distance := target.distance_squared_to(monster.global_position)
			if distance <= closest_distance and (not closest or distance < closest_distance):
				closest_distance = distance
				closest = monster
		if closest:
			closest.deal_damage(DAMAGE)
