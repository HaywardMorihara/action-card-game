extends PointAndClickEffect

const LightningStrike := preload("res://world/attacks/LightningStrike.gd")
const DAMAGE := 1

func request_play(card: Card, game: CardGame) -> void:
	game.begin_aim(card, cast_at, LightningStrike.HIT_RADIUS, _nearest_foe)

func _nearest_foe(target: Vector2) -> Monster:
	var closest: Monster
	var closest_distance := LightningStrike.HIT_RADIUS * LightningStrike.HIT_RADIUS
	for child in GlobalAccess.world.get_node("Monsters").get_children():
		var monster := child as Monster
		if not monster or monster.health <= 0 or monster.is_queued_for_deletion():
			continue
		var distance := target.distance_squared_to(monster.global_position)
		if distance <= closest_distance and (not closest or distance < closest_distance):
			closest_distance = distance
			closest = monster
	return closest

func cast_at(target: Vector2) -> void:
	var world := GlobalAccess.world
	var flash := LightningStrike.new()
	flash.position = world.to_local(target)
	world.add_child(flash)
	var closest := _nearest_foe(target)
	if closest:
		closest.deal_damage(DAMAGE)
