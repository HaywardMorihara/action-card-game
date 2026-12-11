extends Node2D

enum Result { BUMP, TUMBLE, BURST }

const SOUNDS := [
	preload("res://world/entities/monsters/trail_blob/bump.wav"),
	preload("res://world/entities/monsters/trail_blob/tumble.wav"),
	preload("res://world/entities/monsters/trail_blob/burst.wav"),
]
const DURATION := 0.38

var result := Result.TUMBLE
var elapsed := 0.0

func _ready() -> void:
	z_index = 2
	var sound := AudioStreamPlayer2D.new()
	sound.stream = SOUNDS[result]
	sound.volume_db = -6.0
	sound.max_distance = 400.0
	add_child(sound)
	sound.play()

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= DURATION:
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var t := elapsed / DURATION
	var fade := clampf((1.0 - t) * 3.0, 0.0, 1.0)
	modulate.a = fade
	match result:
		Result.BUMP:
			# Staccato white-hot spokes signal damage at the player's feet.
			for i in 7:
				var ray := Vector2.RIGHT.rotated(i * TAU / 7 + 0.18)
				var start := (ray * (4 + 9 * t)).round()
				var end := (ray * (13 + 6 * t)).round()
				draw_line(start, end, Color("#92384a"), 4)
				draw_line(start, end, Color("#fff1bb"), 2)
		Result.TUMBLE:
			# Loose earth skids sideways along the ground when a leap runs out.
			for i in 6:
				var side := -1 if i % 2 == 0 else 1
				var offset_x := side * (5 + (9 + i * 1.5) * t)
				var offset_y := 5.0 - sin(PI * t) * (3 + i % 3 * 2)
				var pos := Vector2(offset_x, offset_y).round()
				draw_rect(Rect2(pos, Vector2(3, 2)), Color("#765a4b"))
				draw_rect(Rect2(pos, Vector2(2, 1)), Color("#edc68a"))
		Result.BURST:
			for i in 8:
				var ray := Vector2.RIGHT.rotated(i * TAU / 8 + 0.22)
				var pos := (ray * (5 + t * 12) + Vector2(0, t * t * 9 - 5)).round()
				draw_rect(Rect2(pos, Vector2(3, 3)), Color("#8c3b49"))
				draw_rect(Rect2(pos, Vector2(2, 2)), Color("#ff996d") if i % 3 else Color("#bad076"))
