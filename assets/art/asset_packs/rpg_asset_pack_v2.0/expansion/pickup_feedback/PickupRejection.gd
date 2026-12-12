extends Node2D
## Optional presentation only. The caller decides why and when to show it.

@export_range(0.1, 10.0, 0.1) var reason_duration := 1.4
@onready var indicator: AnimatedSprite2D = $Indicator
@onready var reason: Label = $Reason
@onready var reason_timer: Timer = $ReasonTimer

func _ready() -> void:
    indicator.animation_finished.connect(_on_indicator_finished)
    reason_timer.timeout.connect(_on_reason_timeout)

func show_rejection(message: String = "") -> void:
    ## Call after the node enters the tree, once per rejected interaction.
    ## Repeated calls restart the one-shot and replace the previous text.
    reason_timer.stop()
    indicator.stop()
    indicator.show()
    indicator.play(&"action_rejected")
    var clean_message := message.strip_edges()
    if clean_message.is_empty():
        reason.hide()
        return
    reason.text = clean_message
    reason.reset_size()
    reason.size = reason.get_combined_minimum_size()
    # The indicator's top is y=-26; keep a two-pixel gap above it.
    reason.position = Vector2(-reason.size.x / 2.0, -28.0 - reason.size.y)
    reason.show()
    reason_timer.start(maxf(reason_duration, 0.1))

func clear_feedback() -> void:
    ## Hide all presentation immediately, for example on successful pickup.
    reason_timer.stop()
    indicator.stop()
    indicator.hide()
    reason.hide()

func _on_indicator_finished() -> void:
    if indicator.animation == &"action_rejected":
        indicator.hide()

func _on_reason_timeout() -> void:
    reason.hide()
