class_name CardEffect extends RefCounted

# TODO Should this be refactored to use await? https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_basics.html#awaiting-for-signals-or-coroutines
var next_effect : CardEffect

func request_play(card: Card, game: CardGame) -> void:
	game.commit_card(card)
	GlobalCardGame.execute.emit(execute)

func get_description() -> String:
	return ""

func execute(world : Area):
	pass
