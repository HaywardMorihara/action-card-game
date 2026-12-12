class_name Card extends Area2D

signal played(card : Card)
signal move_finished

@export var card_name : String;
@export var card_description : String;

@export_file("*.gd") var effect_filepath : String
@onready var effect : CardEffect = load(effect_filepath).new();

@onready var card_image : Sprite2D = $CardImage as Sprite2D;
@onready var collision_shape : CollisionShape2D = $CollisionShape2D as CollisionShape2D;
@onready var card_description_label: Label = $CardDescription

var animation_move_speed : float = 0.1
var hover_displacement : float = 16.0

var resting_position: Vector2
var move_tween: Tween

var is_hovered_over := false
var is_card_selected := false

func _ready() -> void:
	card_description_label.text = card_description
	# Measure before wrapping so short descriptions fit their contents.
	var width := card_description_label.get_minimum_size().x
	card_description_label.custom_minimum_size.x = minf(width, card_description_label.size.x)
	card_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card_description_label.reset_size()
	card_description_label.position.y = collision_shape.shape.get_rect().position.y - 5 - card_description_label.size.y

func play():
	assert(effect, "Card effect must be set in order to play it!")
	GlobalAccess.card_game.play_card(self)

func get_effect_description() -> String:
	return effect.get_description();
	
func get_image_path() -> String:
	# Cannot use 'card_image' because might not be ready yet
	var compressed_texture = $CardImage.texture as CompressedTexture2D;
	return compressed_texture.resource_path;

func move_to_global_pos(target: Vector2) -> void:
	_move_to(^"global_position", target)

func move_to_local_pos(target: Vector2) -> void:
	_move_to(^"position", target)

func _move_to(property: NodePath, target: Vector2) -> void:
	stop_moving()
	move_tween = create_tween()
	move_tween.tween_property(self, property, target, animation_move_speed)
	move_tween.tween_callback(_on_move_finished)

func _on_move_finished() -> void:
	move_tween = null
	move_finished.emit()

func stop_moving() -> void:
	if move_tween:
		move_tween.kill()
		move_tween = null

func _exit_tree() -> void:
	stop_moving()

func scale_to(target : float) -> void:
	var tween : Tween = create_tween() as Tween;
	tween.tween_property(self, "scale", Vector2(target, target), animation_move_speed);
	
func disable_hover() -> void:
	collision_shape.disabled = true;

func enable_hover() -> void:
	collision_shape.disabled = false;

func hover() -> void:
	if not position.is_equal_approx(resting_position):
		return
	move_to_local_pos(resting_position + Vector2(0, -hover_displacement));
	is_hovered_over = true;
	card_description_label.show()

func unhover() -> void:
	card_description_label.hide()
	is_hovered_over = false;
	move_to_local_pos(resting_position);

func _physics_process(delta: float) -> void:
	if is_card_selected:
		global_position = get_global_mouse_position();

func _input(event):
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event.is_action_pressed("player_select"):
		var hand := get_parent().get_parent() as Hand
		if is_hovered_over and hand and hand.hand_enabled and not hand.touch_mode:
			_set_mouse_drag(true)
	if event.is_action_released("player_select"):
		if is_card_selected:
			_set_mouse_drag(false)
			if _overlaps_with_hand():
				card_description_label.visible = is_hovered_over
				move_to_local_pos(resting_position);
			else:
				play();

func set_drag_preview(active: bool) -> void:
	if active:
		card_description_label.hide()
	modulate.a = 0.7 if active else 1.0

func _set_mouse_drag(active: bool) -> void:
	is_card_selected = active
	set_drag_preview(active)
	# Preserve the original mouse drop tolerance without enlarging the artwork.
	var target := Vector2(2, 2) if active else Vector2.ONE
	create_tween().tween_property(collision_shape, "scale", target, animation_move_speed)

func cancel_mouse_drag() -> void:
	_set_mouse_drag(false)
	unhover()

func _on_mouse_entered() -> void:
	GlobalCardGame.mouse_entered_card.emit(self);
	
func _on_mouse_exited() -> void:
	GlobalCardGame.mouse_exited_card.emit(self);

func _overlaps_with_hand() -> bool:
	var overlapping_areas : Array[Area2D] = get_overlapping_areas();
	for oa in overlapping_areas:
		if oa is Hand:
			return true;
	return false
