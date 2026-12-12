extends Node2D
## Optional display only. The bound effect owns its time, position and mechanics.

const LIFETIME := 10.0
const SPIN_RATE := 2.8
const FRAME_COUNT := 8
var _effect: Node2D

func _ready() -> void:
	visible = false
	set_process(false)

## Call after both nodes enter the tree. The effect must expose its elapsed time.
func bind_effect(effect: Node2D) -> void:
	if is_instance_valid(_effect) and _effect.tree_exiting.is_connected(_on_effect_exiting):
		_effect.tree_exiting.disconnect(_on_effect_exiting)
	_effect = effect
	if not is_instance_valid(_effect) or not _effect.is_inside_tree():
		visible = false
		set_process(false)
		return
	_effect.tree_exiting.connect(_on_effect_exiting, CONNECT_ONE_SHOT)
	set_process(true)
	_sync_effect()

func _process(_delta: float) -> void:
	if not is_instance_valid(_effect) or not _effect.is_inside_tree():
		queue_free()
		return
	_sync_effect()

func _sync_effect() -> void:
	# A unit world transform preserves world-unit geometry even if the chosen
	# Ground layer is translated, rotated or scaled. We stay its child for draw order.
	global_transform = Transform2D(0.0, _effect.global_position)
	set_effect_time(float(_effect.get("elapsed")))

## Also available for previews; never advances an independent timer.
func set_effect_time(seconds: float) -> void:
	visible = seconds >= 0.0 and seconds < LIFETIME
	if not visible:
		return
	var phase := fposmod(seconds * SPIN_RATE, TAU / 4.0)
	$Arms.frame = mini(floori(phase * FRAME_COUNT / (TAU / 4.0)), FRAME_COUNT - 1)
	modulate.a = minf(1.0, (LIFETIME - seconds) * 2.0)

func _on_effect_exiting() -> void:
	queue_free()
