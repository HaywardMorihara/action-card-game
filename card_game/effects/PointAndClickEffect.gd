class_name PointAndClickEffect extends CardEffect

func request_play(card: Card, game: CardGame) -> void:
	game.begin_aim(card, cast_at)

func cast_at(_target: Vector2) -> void:
	pass
