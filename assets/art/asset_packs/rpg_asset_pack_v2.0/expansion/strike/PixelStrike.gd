extends Node2D
## Display only. The host supplies the target position, confirmed hit and clock.

const BOLT_DURATION := 0.17
const PULSE_DELAY := 0.06
const PULSE_DURATION := 0.45
const BOLT = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/strike/bolt.png")
const IMPACT = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/strike/impact.png")
const PULSE = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/strike/pulse_100.png")

var radius := 24
var confirmed_hit := false
var configured := false
@onready var bolt: Sprite2D = $Bolt
@onready var pulse: Sprite2D = $Pulse
@onready var impact: Sprite2D = $Impact

func _ready() -> void:
    top_level = true
    bolt.texture = BOLT
    bolt.position = Vector2(-32, -88)
    impact.top_level = true
    impact.texture = IMPACT
    pulse.texture = PULSE
    pulse.position = Vector2(-100, -100)
    configure(24)
    set_effect_time(-1.0)

func configure(pulse_radius: int) -> bool:
    confirmed_hit = false
    configured = false
    bolt.hide()
    pulse.hide()
    impact.hide()
    if pulse_radius != 24 and pulse_radius != 100:
        return false
    radius = pulse_radius
    configured = true
    return true

## The single-target host calls this only after identifying the actual hit foe.
## Call again if the chosen position needs to move with the target.
func set_hit_position(world_position: Vector2) -> void:
    confirmed_hit = true
    impact.global_position = world_position - Vector2(8, 8)

func set_effect_time(seconds: float) -> void:
    if not configured:
        bolt.hide()
        pulse.hide()
        impact.hide()
        return
    bolt.visible = seconds >= 0.0 and seconds < BOLT_DURATION
    if bolt.visible:
        var frame := mini(int(seconds / BOLT_DURATION * 3), 2)
        bolt.region_rect = Rect2(frame * 65, 0, 65, 105)
    var age := seconds - PULSE_DELAY
    var active := age >= 0.0 and age < PULSE_DURATION
    pulse.visible = active and radius == 100
    impact.visible = active and radius == 24 and confirmed_hit
    if active:
        var frame := mini(int(age / PULSE_DURATION * 6), 5)
        if pulse.visible:
            pulse.region_rect = Rect2(frame * 201, 0, 201, 201)
        if impact.visible:
            impact.region_rect = Rect2(frame * 17, 0, 17, 17)
