extends Node2D

const HIT_RADIUS := 24.0
const THUNDER := preload("res://world/attacks/lightning_thunder.wav")
const BOLT_DURATION := 0.17
const PULSE_DELAY := 0.06
const PULSE_DURATION := 0.45
const PULSE_SEGMENTS := 36
const BOLT := [
	Vector2(16, -82), Vector2(-8, -59), Vector2(7, -53),
	Vector2(-13, -30), Vector2(5, -27), Vector2.ZERO,
]
const BRANCH := [Vector2(-8, -59), Vector2(-20, -49), Vector2(-17, -42), Vector2(-30, -34)]
const SPARKS := [Vector2(-19, -4), Vector2(14, -12), Vector2(18, 6), Vector2(-9, 13)]

var pulse_radius := HIT_RADIUS
var elapsed := 0.0
var duration: float

func _ready() -> void:
	z_index = 10
	var thunder := AudioStreamPlayer.new()
	thunder.stream = THUNDER
	thunder.volume_db = -3.0
	add_child(thunder)
	thunder.play()
	duration = maxf(PULSE_DELAY + PULSE_DURATION, THUNDER.get_length())

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()
	if elapsed >= duration:
		queue_free()

func _draw() -> void:
	if elapsed < BOLT_DURATION:
		_draw_bolt(1.0 - ease(elapsed / BOLT_DURATION, 2.0))
	var pulse_progress := (elapsed - PULSE_DELAY) / PULSE_DURATION
	if pulse_progress >= 0.0 and pulse_progress < 1.0:
		_draw_pulse(pulse_progress)

func _draw_bolt(opacity: float) -> void:
	draw_polyline(PackedVector2Array(BRANCH), Color(0.36, 0.77, 1.0, opacity), 2.0)
	draw_polyline(PackedVector2Array(BOLT), Color(0.19, 0.43, 0.98, opacity * 0.45), 9.0)
	draw_polyline(PackedVector2Array(BOLT), Color(0.36, 0.79, 1.0, opacity), 5.0)
	draw_polyline(PackedVector2Array(BOLT), Color(0.95, 0.99, 1.0, opacity), 2.0)
	for spark: Vector2 in SPARKS:
		draw_rect(Rect2(spark, Vector2(2, 2)), Color(0.82, 0.96, 1.0, opacity))

func _draw_pulse(progress: float) -> void:
	var radius := lerpf(4.0, pulse_radius, ease(progress, 0.65))
	var opacity := 1.0 - progress * progress
	var ring := PackedVector2Array()
	for segment in PULSE_SEGMENTS:
		var angle := TAU * segment / PULSE_SEGMENTS
		var offset := sin(angle * 11.0 + progress * 17.0) * 1.65
		ring.append(Vector2.from_angle(angle) * (radius + offset))
	ring.append(ring[0])
	draw_polyline(ring, Color(0.19, 0.55, 1.0, opacity * 0.65), 5.0)
	draw_polyline(ring, Color(0.42, 0.86, 1.0, opacity), 2.5)
	draw_polyline(ring, Color(0.90, 0.98, 1.0, opacity), 1.0)
