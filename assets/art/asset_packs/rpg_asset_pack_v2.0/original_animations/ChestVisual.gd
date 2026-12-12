extends AnimatedSprite2D
## Optional visual-only adapter for the supplied 17px chest sheet.
## The caller owns interaction, persistence and the desired open state.

const DEFAULT_FRAMES: SpriteFrames = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/original_animations/sprite_frames.tres")

@export var initially_open := false
var _desired_open := false
var _state_initialized := false

func _ensure_frames() -> void:
	if sprite_frames == null:
		sprite_frames = DEFAULT_FRAMES

func _ready() -> void:
	_ensure_frames()
	if not animation_finished.is_connected(_on_visual_animation_finished):
		animation_finished.connect(_on_visual_animation_finished)
	if not _state_initialized:
		set_open_immediate(initially_open)

func set_open_immediate(opened: bool) -> void:
	## Use on load, including before this node enters the scene tree. This
	## cancels any active transition and displays the requested endpoint.
	_ensure_frames()
	_state_initialized = true
	_desired_open = opened
	play(&"chest_open" if opened else &"chest_closed")

func set_open(opened: bool) -> void:
	## Animate a state change. A request in the current direction is a no-op.
	## On reversal, preserve the visible middle frame and reverse its progress;
	## if still at the original endpoint, return to that endpoint immediately.
	_ensure_frames()
	if not _state_initialized:
		set_open_immediate(initially_open)
	if opened == _desired_open:
		return
	var previous_animation := animation
	var previous_frame := frame
	var previous_progress := frame_progress
	_desired_open = opened
	if previous_animation == &"chest_opening" and not opened:
		if previous_frame == 0:
			set_open_immediate(false)
		else:
			play(&"chest_closing")
			set_frame_and_progress(1, clampf(1.0 - previous_progress, 0.0, 1.0))
	elif previous_animation == &"chest_closing" and opened:
		if previous_frame == 0:
			set_open_immediate(true)
		else:
			play(&"chest_opening")
			set_frame_and_progress(1, clampf(1.0 - previous_progress, 0.0, 1.0))
	else:
		play(&"chest_opening" if opened else &"chest_closing")

func _on_visual_animation_finished() -> void:
	# Guard against the completion signal from either one-frame static state.
	if animation == &"chest_opening" and _desired_open:
		set_open_immediate(true)
	elif animation == &"chest_closing" and not _desired_open:
		set_open_immediate(false)
