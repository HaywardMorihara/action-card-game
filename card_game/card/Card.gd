class_name Card extends Area2D

signal played(card : Card)
signal move_finished

@export var card_name : String;
@export var card_description : String;

@export_file("*.gd") var effect_filepath : String
@onready var effect : CardEffect = load(effect_filepath).new();

@onready var card_image : Sprite2D = $CardImage as Sprite2D;
@onready var collision_shape : CollisionShape2D = $CollisionShape2D as CollisionShape2D;
@onready var card_description_label : RichTextLabel = $CardDescription as RichTextLabel;

var animation_move_speed : float = 0.1
var hover_scale : float = 2.0
var hover_displacement : float = 16.0

var resting_position: Vector2
var move_tween: Tween

var is_hovered_over := false
var is_card_selected := false

func _ready() -> void:
	card_description_label.text = card_description;
	card_description_label.hide();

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
#	scale_to(hover_scale);
	move_to_local_pos(resting_position + Vector2(0, -hover_displacement));
	is_hovered_over = true;
	_display_card_description();

func unhover() -> void:
	_hide_card_description();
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
			is_card_selected = true
			scale_to(hover_scale);
	if event.is_action_released("player_select"):
		if is_card_selected:
			is_card_selected = false;
			scale_to(1.0);
			if _overlaps_with_hand():
				move_to_local_pos(resting_position);
			else:
				play();

func cancel_mouse_drag() -> void:
	is_card_selected = false
	scale_to(1.0)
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

func _display_card_description() -> void:
	card_description_label.show();

func _hide_card_description() -> void:
	card_description_label.hide();
