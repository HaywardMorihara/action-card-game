extends Node2D

const TRAVEL_FADE_SPEED := 2.4

@onready var world : Area;
@onready var card_game : CardGame = %CardGame as CardGame;
@onready var transition_effects : TransitionEffects = $TransitionEffects as TransitionEffects;
@onready var touch_joystick: TouchJoystick = $GUI/TouchJoystick
@onready var pause_menu : Control = %PauseMenu as Control;

@export var card_game_transition_speed : float = 0.1;
var card_game_default_pos : Vector2;
var card_game_offset_pos : Vector2;

const main_menu_scene_path : String = "res://ui/menus/MainMenu.tscn" as String;

# You can either
# 1. Pause the World (e.g. the Player's hand is up)
# 2. Disable the CardGame (e.g. when the Player is aiming)
# and you can do both (e.g. when the game is paused)
# Having to do a "stack" because different sources might pause the World / disable the hand 
# (e.g. the Player looking at their hand will pause the World, and so will the menu, but the World
# shouldn't resume until both have returned)
var world_pause_count := 0;
var touch_mode := false
var suppress_emulated_mouse := false
var web_canvas: JavaScriptObject
var web_window: JavaScriptObject
var web_input_callback: JavaScriptObject

func _ready() -> void:
	_set_touch_mode(DisplayServer.is_touchscreen_available())
	get_viewport().size_changed.connect(_on_viewport_resized)
	if OS.has_feature("web"):
		web_canvas = JavaScriptBridge.get_interface("document").getElementById("canvas")
		if web_canvas:
			# Godot 4.3 Web converts touchcancel into a regular touch release.
			# Capture the cancellation before it reaches the engine's canvas listener.
			web_input_callback = JavaScriptBridge.create_callback(_on_web_input_interrupted)
			web_canvas.addEventListener("touchcancel", web_input_callback, true)
			# A letterboxed Web canvas can resize while its logical viewport stays fixed.
			web_window = JavaScriptBridge.get_interface("window")
			web_window.addEventListener("resize", web_input_callback)
	# Card Effect Signals
	GlobalCardGame.execute.connect(_on_execute_call_card_effect);
	# CardGame Signals
	GlobalCardGame.hand_hovered_change.connect(_on_hand_hovered_change)
	card_game.selection_active_changed.connect(_on_hand_hovered_change)
	# World Signals
	GlobalSignals.transition_to.connect(_on_area_transition);
	GlobalSignals.scene_transition_to.connect(_on_scene_transition_to);
	GlobalSignals.player_lost.connect(_on_player_lost);
	
	if GlobalState.last_playmat_data.area_id != null:
		var area_id := GlobalState.last_playmat_data.area_id;
		var area_scene_path = AreaRegistry.area_id_to_scene_path[GlobalState.last_playmat_data.area_id];
		var area_scene : Resource = load(AreaRegistry.area_id_to_scene_path[GlobalState.last_playmat_data.area_id]);
		world = area_scene.instantiate();
		add_child(world);
	
	card_game_default_pos = card_game.position;
	card_game_offset_pos = card_game.position + Vector2(0, get_viewport_rect().size.y/2);
	
	_transition_in();

func _input(event: InputEvent) -> void:
	if not is_node_ready():
		return
	if event is InputEventScreenTouch and event.canceled:
		_interrupt_input()
		get_viewport().set_input_as_handled()
		return
	# Menus and aim own the next input, including Escape. Hand inspection
	# pauses the area too, but still accepts a drag or a different card.
	if card_game.aimer:
		if event.is_action_pressed("ui_cancel"):
			card_game.cancel_aim()
			get_viewport().set_input_as_handled()
		return
	if card_game.selection:
		if event.is_action_pressed("ui_cancel"):
			card_game.cancel_selection()
			get_viewport().set_input_as_handled()
		return
	if pause_menu.visible:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
			resume_game()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
		if card_game.hand.inspected_card:
			card_game.hand.cancel_touch()
		elif world_pause_count == 0:
			pause_game()
		get_viewport().set_input_as_handled()
		return
	if not card_game.hand.hand_enabled:
		return
	if event is InputEventMouse:
		if event.device == InputEvent.DEVICE_ID_EMULATION:
			_set_touch_mode(true)
			if event is InputEventMouseButton and event.pressed:
				suppress_emulated_mouse = (
					touch_joystick.contains(event.position)
					or card_game.hand.can_start_touch(event.position)
					or card_game.hand.inspected_card != null
				)
			if suppress_emulated_mouse:
				get_viewport().set_input_as_handled()
				if event is InputEventMouseButton and not event.pressed:
					suppress_emulated_mouse = false
		elif touch_joystick.finger == -1 and card_game.hand.touch_finger == -1:
			_set_touch_mode(false)
			if not card_game.pile_busy and card_game.hand.handle_mouse(event):
				get_viewport().set_input_as_handled()
		return
	if (event is InputEventScreenTouch or event is InputEventScreenDrag) and event.device != InputEvent.DEVICE_ID_EMULATION:
		_set_touch_mode(true)
		if (not card_game.pile_busy and card_game.hand.handle_touch(event)) or touch_joystick.handle_touch(event):
			get_viewport().set_input_as_handled()

func _set_touch_mode(enabled: bool) -> void:
	touch_mode = enabled
	touch_joystick.visible = touch_mode and not get_tree().paused
	card_game.set_touch_mode(enabled)

func _reset_touch_controls() -> void:
	touch_joystick.reset()
	card_game.hand.cancel_touch()

func _on_viewport_resized() -> void:
	if card_game.aimer and card_game.aimer.touch_finger != -1:
		card_game.cancel_aim()
	suppress_emulated_mouse = false
	_reset_touch_controls()

func _on_web_input_interrupted(args: Array) -> void:
	if args[0].type == "resize":
		_on_viewport_resized()
	else:
		_interrupt_input()

func _interrupt_input() -> void:
	suppress_emulated_mouse = false
	card_game.cancel_selection()
	card_game.cancel_aim()
	_reset_touch_controls()

func _notification(what: int) -> void:
	if (what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_OUT) and is_node_ready():
		_interrupt_input()

func _exit_tree() -> void:
	if web_canvas:
		web_canvas.removeEventListener("touchcancel", web_input_callback, true)
		web_window.removeEventListener("resize", web_input_callback)
		web_input_callback = null
		web_window = null
		web_canvas = null
	GlobalAccess.touch_movement = Vector2.ZERO

func _on_pause_menu_resume() -> void:
	resume_game();

func pause_game():
	GlobalCardGame.disable_hand.emit();
	pause_world();
	pause_menu.show();

func resume_game():
	GlobalCardGame.enable_hand.emit();
	resume_world();
	pause_menu.hide();

func pause_world():
	world_pause_count += 1;
	get_tree().paused = true;
	touch_joystick.hide()
	touch_joystick.reset()
	
func resume_world():
	world_pause_count -= 1;
	if world_pause_count == 0:
		get_tree().paused = false;
		touch_joystick.visible = touch_mode

# Card Effect Signals
# TODO Should this be refactored to use https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_basics.html#awaiting-for-signals-or-coroutines
func _on_execute_call_card_effect(card_effect : Callable) -> void:
	card_effect.call(world);

# CardGame Signals
func _on_hand_hovered_change(is_hovered : bool) -> void:
	# NOTE: Right now, you can NOT pause subtrees. So CardGame is set to PROCESS_MODE.ALWAYS
	if is_hovered:
		pause_world();
	if not is_hovered:
		resume_world();

# World Signals
func _on_area_transition(next_area_scene : Resource, player_starting_id : String) -> void:
	GlobalCardGame.disable_hand.emit();
	pause_world();
	
	var slide_out := create_tween()
	slide_out.tween_property(card_game, "position", card_game_offset_pos, card_game_transition_speed / TRAVEL_FADE_SPEED)

	transition_effects.visible = true
	transition_effects.play(TransitionEffects.Effect.DIM_OUT, TRAVEL_FADE_SPEED)

	var speed_boost_remaining := world.player.speed_boost_remaining
	var next_area: Area = next_area_scene.instantiate()
	next_area.player_starting_id = player_starting_id
	await transition_effects.effect_finished

	world.queue_free()
	add_child(next_area)
	next_area.player.speed_boost_remaining = speed_boost_remaining
	world = next_area

	var slide_in := create_tween()
	slide_in.tween_property(card_game, "position", card_game_default_pos, card_game_transition_speed / TRAVEL_FADE_SPEED)
	transition_effects.play(TransitionEffects.Effect.DIM_IN, TRAVEL_FADE_SPEED)
	await transition_effects.effect_finished

	# The field and the hand become playable together, after both are visible.
	transition_effects.visible = false
	GlobalCardGame.enable_hand.emit()
	resume_world()

func _on_scene_transition_to(next_scene_path : String) -> void:
	GlobalCardGame.disable_hand.emit();
	pause_world();
	
	var tween : Tween = create_tween() as Tween;
	tween.tween_property(card_game, "position", card_game_offset_pos, card_game_transition_speed);
	
	transition_effects.visible = true;
	transition_effects.play(TransitionEffects.Effect.DIM_OUT);
	
	await transition_effects.effect_finished
	
	GlobalCardGame.enable_hand.emit();
	resume_world();
	
	get_tree().change_scene_to_file(next_scene_path);
	
func _transition_in() -> void:
	transition_effects.visible = true;
	transition_effects.play(TransitionEffects.Effect.DIM_IN);

	await transition_effects.effect_finished;
	transition_effects.visible = false;

# The signal is emitted _after_ the Player death animation is completed
func _on_player_lost() -> void:
	_reset_touch_controls()
	GlobalSignals.scene_transition_to.emit("res://ui/menus/GameOverMenu.tscn");
