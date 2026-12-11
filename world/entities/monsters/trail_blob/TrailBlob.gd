extends Monster

enum Phase { WATCH, NOTICE, WINDUP, LEAP, REST }
enum Pose { WATCH, BLINK, HOP, COIL, LEAP, SPLAT, DAZED }

const Aftermath = preload("res://world/entities/monsters/trail_blob/BlobAftermath.gd")
const COIL_SOUND = preload("res://world/entities/monsters/trail_blob/coil.wav")
const FORAGE_PATCH := [Vector2(-12, -5), Vector2(3, 7), Vector2(7, -3)]
const NOTICE_TIME := 0.34
const ATTACK_RANGE := 42.0
const LEAP_DISTANCE := 48.0
const WINDUP_TIME := 0.72
const LEAP_TIME := 0.27
const REST_TIME := 1.05

@export var forages_at_rest := false

@onready var home := position
@onready var berry: Sprite2D = $Sprite2D
@onready var voice: AudioStreamPlayer2D = $Voice

var phase := Phase.WATCH
var phase_time := 0.0
var leap_direction := Vector2.RIGHT
var hopping := false
var alert := false
var forage_spot := 0
var forage_wait := 0.5

func _ready() -> void:
	super._ready()
	phase_time = randf_range(0.0, 1.5)
	draw_pickup_scene = preload("res://world/entities/monsters/trail_blob/TrailDraw.tscn")
	if forages_at_rest:
		var awareness := CircleShape2D.new()
		awareness.radius = 112.0
		$PlayerDetectionArea/CollisionShape2D.shape = awareness

func _physics_process(delta: float) -> void:
	phase_time += delta
	var player: Player = GlobalAccess.world.player
	if not pull_velocity.is_zero_approx():
		move_and_collide(pull_velocity.limit_length(200.0) * delta)
		pull_velocity = Vector2.ZERO
		_set_phase(Phase.REST)
		return

	match phase:
		Phase.WATCH:
			hopping = false
			if player.current_state != Player.PlayerState.ACTIVE:
				return
			if not player_detection_area.overlaps_body(player):
				alert = false
				if forages_at_rest:
					_forage(delta)
				return
			var to_player := player.global_position - global_position
			if not is_zero_approx(to_player.x):
				berry.flip_h = to_player.x < 0
			if forages_at_rest and not alert:
				alert = true
				_set_phase(Phase.NOTICE)
			elif to_player.length() <= ATTACK_RANGE:
				leap_direction = to_player.normalized() if not to_player.is_zero_approx() else Vector2.RIGHT
				_set_phase(Phase.WINDUP)
				voice.stream = COIL_SOUND
				voice.play()
			else:
				hopping = true
				move_and_collide(to_player.normalized() * speed * delta)
		Phase.NOTICE:
			if phase_time >= NOTICE_TIME:
				_set_phase(Phase.WATCH)
		Phase.WINDUP:
			if phase_time >= WINDUP_TIME:
				_set_phase(Phase.LEAP)
		Phase.LEAP:
			var step := minf(delta, LEAP_TIME - (phase_time - delta))
			var collision := move_and_collide(leap_direction * LEAP_DISTANCE / LEAP_TIME * step)
			if collision or phase_time >= LEAP_TIME:
				var hit_player := collision and collision.get_collider() == player
				var old_health := player.health
				if hit_player:
					player.damage(damage)
				if player.health < old_health:
					_show_result(Aftermath.Result.BUMP, player.global_position)
				else:
					_show_result(Aftermath.Result.TUMBLE, global_position)
				_set_phase(Phase.REST)
		Phase.REST:
			if phase_time >= REST_TIME:
				_set_phase(Phase.WATCH)

func _forage(delta: float) -> void:
	if forage_wait > 0.0:
		forage_wait -= delta
		return
	var target: Vector2 = home + FORAGE_PATCH[forage_spot]
	var next := position.move_toward(target, 27.0 * delta)
	var step := next - position
	berry.flip_h = step.x < 0
	hopping = true
	var collision := move_and_collide(step)
	if collision or position.distance_to(target) < 0.5:
		forage_spot = (forage_spot + 1) % FORAGE_PATCH.size()
		forage_wait = 0.75

func _set_phase(next: Phase) -> void:
	phase = next
	phase_time = 0.0

func _process(_delta: float) -> void:
	var offset := Vector2.ZERO
	berry.modulate = Color.WHITE
	match phase:
		Phase.WATCH:
			var bob := fmod(phase_time, 0.40)
			if hopping and bob < 0.21:
				berry.frame = Pose.HOP
				offset.y = -2
			else:
				berry.frame = Pose.BLINK if fmod(phase_time, 2.4) < 0.13 else Pose.WATCH
		Phase.NOTICE:
			berry.frame = Pose.HOP
			offset.y = -roundf(sin(PI * phase_time / NOTICE_TIME) * 3)
		Phase.WINDUP:
			berry.frame = Pose.COIL
			offset = (-leap_direction * 2).round()
			if phase_time > WINDUP_TIME - 0.14:
				berry.modulate = Color(1.6, 1.4, 1.0)
		Phase.LEAP:
			berry.frame = Pose.LEAP
			offset.y = -roundf(sin(PI * phase_time / LEAP_TIME) * 7)
		Phase.REST:
			berry.frame = Pose.SPLAT if phase_time < 0.22 else Pose.DAZED
	berry.position = offset
	queue_redraw()

func _draw() -> void:
	# Ground shadow stays put through the jump.
	draw_rect(Rect2(-7, 5, 15, 3), Color(0.10, 0.12, 0.12, 0.38))
	draw_rect(Rect2(-5, 4, 11, 5), Color(0.10, 0.12, 0.12, 0.18))
	if phase == Phase.NOTICE:
		var side := -1 if berry.flip_h else 1
		var glint := Vector2(side * 9, -13)
		draw_line(glint, glint + Vector2(side * 2, -3), Color("#ffdd91"), 2)
		draw_line(glint + Vector2(side * 2, 3), glint + Vector2(side * 5, 2), Color("#ffdd91"), 2)
	if phase != Phase.WINDUP:
		return
	var across := leap_direction.orthogonal()
	var ink := Color("#663448")
	var light := Color("#ffdd91")
	# The chevrons stop tracking as soon as the blob crouches.
	for i in 3:
		var point := (leap_direction * (17 + i * 12) + Vector2(0, 4)).round()
		var left := (point - leap_direction * 4 + across * 4).round()
		var right := (point - leap_direction * 4 - across * 4).round()
		var chevron := PackedVector2Array([left, point, right])
		draw_polyline(chevron, ink, 4)
		if phase_time / WINDUP_TIME >= i * 0.24:
			draw_polyline(chevron, light, 2)

func _show_result(result: Aftermath.Result, at: Vector2) -> void:
	var effect := Aftermath.new()
	effect.result = result
	effect.position = GlobalAccess.world.to_local(at)
	GlobalAccess.world.add_child(effect)

func queue_destroy() -> void:
	if not is_queued_for_deletion():
		_show_result(Aftermath.Result.BURST, global_position)
	super.queue_destroy()
