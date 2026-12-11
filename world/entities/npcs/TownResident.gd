extends Interactive

@export var resident_name: String
@export_multiline var greeting: String

@onready var talk_button: Button = $Talk
@onready var speech: PanelContainer = $Speech

var in_reach := false
var can_talk := true

func _ready() -> void:
	$Speech/Margin/Content/Speaker.text = resident_name
	$Speech/Margin/Content/Greeting.text = greeting
	_update_talk_label()
	GlobalCardGame.disable_hand.connect(_suspend_talk)
	GlobalCardGame.enable_hand.connect(_resume_talk)

func _interaction() -> void:
	in_reach = true
	talk_button.visible = can_talk

func _exit_interaction() -> void:
	in_reach = false
	talk_button.hide()
	_close_greeting()

func _unhandled_input(event: InputEvent) -> void:
	if talk_button.visible and event.is_action_pressed("talk"):
		get_viewport().set_input_as_handled()
		_toggle_greeting()

func _toggle_greeting() -> void:
	if speech.visible:
		_close_greeting()
	else:
		speech.show()
		_update_talk_label()

func _close_greeting() -> void:
	speech.hide()
	_update_talk_label()

func _update_talk_label() -> void:
	var caption := "Close" if speech.visible else "Talk"
	if not DisplayServer.is_touchscreen_available():
		for binding in InputMap.action_get_events("talk"):
			if binding is InputEventKey:
				var key := DisplayServer.keyboard_get_keycode_from_physical(binding.physical_keycode)
				caption += " [%s]" % OS.get_keycode_string(key)
				break
	talk_button.text = caption

func _suspend_talk() -> void:
	can_talk = false
	talk_button.hide()
	_close_greeting()

func _resume_talk() -> void:
	can_talk = true
	talk_button.visible = in_reach
