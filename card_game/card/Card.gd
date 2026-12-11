class_name Card extends Node2D

signal played(card : Card)
signal move_finished

@export var card_name : String;
@export var card_description : String;

@export_file("*.gd") var effect_filepath : String
@onready var effect : CardEffect = load(effect_filepath).new();

@onready var card_image : Sprite2D = $CardImage as Sprite2D;

var animation_move_speed : float = 0.1
var resting_position: Vector2
var move_tween: Tween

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
	
func set_hand_face(in_hand: bool) -> void:
	$CardTemplate.visible = not in_hand
	card_image.position = Vector2.ZERO if in_hand else Vector2(0, -11)
	queue_redraw()

func _draw() -> void:
	if is_node_ready() and not $CardTemplate.visible:
		draw_rect(Rect2(-30, -32, 60, 64), Color("#bca47a"))
		draw_rect(Rect2(-28, -30, 56, 60), Color("#28373b"))
