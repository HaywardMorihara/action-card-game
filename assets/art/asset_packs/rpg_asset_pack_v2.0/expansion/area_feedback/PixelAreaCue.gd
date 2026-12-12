extends Node2D
## Optional display only. The effect owns time, position and all mechanics.

enum Kind { THUNDERBOLT, DARK_HOLE }
const THUNDERBOLT_WINDUP := 0.65
const DARK_HOLE_LIFETIME := 10.0

@export var kind: Kind = Kind.THUNDERBOLT:
	set(value):
		kind = value
		if is_node_ready():
			_update_visuals()
var effect_elapsed: float = -1.0

func _ready() -> void:
	_update_visuals()

func set_effect_time(seconds: float) -> void:
	effect_elapsed = seconds
	if is_node_ready():
		_update_visuals()

func _update_visuals() -> void:
	$Thunderbolt.visible = kind == Kind.THUNDERBOLT and effect_elapsed >= 0.0 and effect_elapsed < THUNDERBOLT_WINDUP
	$Pull.visible = kind == Kind.DARK_HOLE and effect_elapsed >= 0.0 and effect_elapsed < DARK_HOLE_LIFETIME
	$Core.visible = $Pull.visible
	if $Thunderbolt.visible:
		$Thunderbolt.frame = clampi(floori(effect_elapsed * 4.0 / THUNDERBOLT_WINDUP), 0, 3)
