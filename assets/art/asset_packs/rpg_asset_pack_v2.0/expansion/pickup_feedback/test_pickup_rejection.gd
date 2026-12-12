extends SceneTree

func _initialize() -> void:
    call_deferred("run")

func check(value: bool, message: String) -> bool:
    if not value:
        push_error("FAIL: " + message)
        quit(1)
    return value

func run() -> void:
    var path := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/pickup_feedback/PickupRejection.tscn"
    var visual = (load(path) as PackedScene).instantiate()
    root.add_child(visual)
    await process_frame
    var icon := visual.get_node("Indicator") as AnimatedSprite2D
    var label := visual.get_node("Reason") as Label
    var timer := visual.get_node("ReasonTimer") as Timer
    if not check(not icon.visible and not label.visible and icon.position == Vector2(0,-18), "initial state or anchor"): return
    if not check(icon.sprite_frames.has_animation("action_rejected") and not icon.sprite_frames.get_animation_loop("action_rejected"), "missing one-shot"): return
    if not check(icon.sprite_frames.get_frame_count("action_rejected") == 4 and icon.sprite_frames.get_frame_texture("action_rejected",0).get_size() == Vector2(16,16), "wrong cue cells"): return
    visual.reason_duration = 1.2
    visual.show_rejection("Hand full")
    if not check(icon.visible and label.visible and label.text == "Hand full" and label.mouse_filter == Control.MOUSE_FILTER_IGNORE, "cue and reason not visible"): return
    if not check(label.position.y + label.size.y <= -28.0 and absf(label.position.x + label.size.x/2.0) < 0.01, "reason overlaps icon or is off-center"): return
    await create_timer(0.16).timeout
    if not check(icon.frame > 0, "cue did not advance"): return
    var frame_before_pause := icon.frame
    paused = true
    await create_timer(0.18,true).timeout
    if not check(icon.frame == frame_before_pause and not timer.is_stopped(), "cue did not inherit pause"): return
    paused = false
    visual.show_rejection("No cards")
    if not check(icon.visible and icon.frame == 0 and label.text == "No cards", "repeat did not restart and replace reason"): return
    await create_timer(0.65).timeout
    if not check(not icon.visible and label.visible, "icon lifetime or reason hold incorrect"): return
    await create_timer(0.75).timeout
    if not check(not label.visible and timer.is_stopped(), "reason did not expire"): return
    visual.show_rejection("")
    if not check(icon.visible and not label.visible, "empty reason should show only icon"): return
    visual.clear_feedback()
    if not check(not icon.visible and not label.visible and timer.is_stopped(), "clear did not stop feedback"): return
    visual.show_rejection("Temporary")
    visual.queue_free()
    # queue_free completes at the end of a frame; wait through that boundary.
    await process_frame
    await process_frame
    if not check(not is_instance_valid(visual), "queued helper was not freed"): return
    print("PASS: 16px placement, one-shot, optional reason, pause, repeat, expiry, clear and cleanup")
    quit(0)
