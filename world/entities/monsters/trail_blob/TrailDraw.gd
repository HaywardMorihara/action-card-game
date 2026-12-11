extends DrawPickup

const DRAW_SOUND = preload("res://world/entities/monsters/trail_blob/draw.wav")

func picked_up() -> void:
	super.picked_up()
	var feedback := Label.new()
	feedback.text = "Card drawn"
	feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback.mouse_filter = Control.MOUSE_FILTER_IGNORE
	feedback.z_index = 2
	feedback.add_theme_font_size_override("font_size", 10)
	feedback.add_theme_color_override("font_color", Color("#fff1b9"))
	feedback.add_theme_color_override("font_outline_color", Color("#323d38"))
	feedback.add_theme_constant_override("outline_size", 2)
	var world := GlobalAccess.world
	feedback.position = world.to_local(global_position) - Vector2(feedback.get_minimum_size().x / 2.0, 20)
	world.add_child(feedback)

	var sound := AudioStreamPlayer2D.new()
	sound.stream = DRAW_SOUND
	sound.volume_db = -7.0
	feedback.add_child(sound)
	sound.play()

	var rise := feedback.create_tween()
	rise.tween_property(feedback, "position:y", feedback.position.y - 9, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	rise.tween_interval(0.32)
	rise.tween_property(feedback, "modulate:a", 0.0, 0.17)
	rise.tween_callback(feedback.queue_free)
