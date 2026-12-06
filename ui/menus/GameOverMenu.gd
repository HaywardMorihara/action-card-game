extends Control

const main_scene_path : String = "res://Main.tscn"

func _ready() -> void:
	if not GlobalState.save_data_exists():
		$ResumeButton.text = "Retry"

func _on_resume_button_pressed() -> void:
	if GlobalState.save_data_exists():
		GlobalState.load()
	else:
		GlobalState.reset()
	get_tree().change_scene_to_file.call_deferred(main_scene_path)

func _on_main_menu_button_pressed() -> void:
	get_tree().change_scene_to_file.call_deferred("res://ui/menus/MainMenu.tscn")
