extends SceneTree

const PACK = "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/strike/"

func _initialize() -> void:
    call_deferred("run_test")

func check(ok: bool, message: String) -> bool:
    if not ok:
        push_error("FAIL: " + message)
        quit(1)
    return ok

func run_test() -> void:
    var parent := Node2D.new()
    parent.position = Vector2(50, 60)
    parent.scale = Vector2(2, 2)
    root.add_child(parent)
    var cue = load(PACK + "PixelStrike.tscn").instantiate()
    parent.add_child(cue)
    await process_frame
    cue.global_position = Vector2(120, 130)
    if not check(cue.is_set_as_top_level() and cue.global_scale.is_equal_approx(Vector2.ONE), "inherited transform altered cue scale"): return
    if not check(cue.bolt.position == Vector2(-32,-88), "bolt impact anchor"): return
    if not check(cue.configure(24), "single-target mode rejected"): return
    cue.set_effect_time(0.0)
    if not check(cue.bolt.visible and not cue.pulse.visible and not cue.impact.visible, "bolt initial visibility or miss spark"): return
    cue.set_effect_time(0.08)
    if not check(cue.bolt.visible and not cue.pulse.visible and not cue.impact.visible, "single target miss must not show a ring or hit spark"): return
    cue.set_hit_position(Vector2(132, 135))
    cue.set_effect_time(0.08)
    if not check(cue.impact.visible and not cue.pulse.visible and cue.impact.global_position == Vector2(124,127), "confirmed hit spark position"): return
    cue.global_position = Vector2(180, 170)
    if not check(cue.impact.global_position == Vector2(124,127), "moving cue moved confirmed hit spark"): return
    cue.set_effect_time(0.10)
    if not check(cue.impact.global_position == Vector2(124,127) and cue.impact.is_visible_in_tree(), "clock update moved or hid confirmed hit spark"): return
    cue.set_hit_position(Vector2(140, 150))
    if not check(cue.impact.global_position == Vector2(132,142), "moving-foe hit position did not update"): return
    cue.hide()
    if not check(not cue.impact.is_visible_in_tree(), "hidden cue leaves impact visible"): return
    cue.show()
    for frame in range(3):
        cue.set_effect_time((frame + 0.5) * cue.BOLT_DURATION / 3.0)
        if not check(cue.bolt.region_rect == Rect2(frame * 65,0,65,105), "bolt frame timing"): return
    for frame in range(6):
        cue.set_effect_time(cue.PULSE_DELAY + (frame + 0.5) * cue.PULSE_DURATION / 6.0)
        if not check(cue.impact.region_rect == Rect2(frame * 17,0,17,17), "impact frame timing"): return
    cue.set_effect_time(0.17)
    if not check(not cue.bolt.visible and cue.impact.visible, "bolt end and impact timing"): return
    cue.set_effect_time(0.511)
    if not check(not cue.bolt.visible and not cue.impact.visible, "impact end"): return
    if not check(cue.configure(100), "area mode rejected"): return
    cue.set_effect_time(0.059)
    if not check(cue.bolt.visible and not cue.pulse.visible and not cue.impact.visible, "area pulse begins too early"): return
    cue.set_effect_time(0.06)
    if not check(cue.pulse.visible and not cue.impact.visible and cue.pulse.position == Vector2(-100,-100), "area pulse alignment/start"): return
    for frame in range(6):
        cue.set_effect_time(cue.PULSE_DELAY + (frame + 0.5) * cue.PULSE_DURATION / 6.0)
        if not check(cue.pulse.region_rect == Rect2(frame * 201,0,201,201), "area pulse frame timing"): return
    cue.set_effect_time(0.51)
    if not check(not cue.pulse.visible, "area pulse did not end"): return
    if not check(not cue.configure(25), "unsupported radius accepted"): return
    cue.set_effect_time(0.1)
    if not check(not cue.bolt.visible and not cue.pulse.visible and not cue.impact.visible, "invalid mode reappeared"): return
    if DirAccess.open("res://world") == null:
        print("SKIP: current-game constant comparison (standalone pack)")
    else:
        if not check(FileAccess.file_exists("res://world/attacks/LightningStrike.gd") and FileAccess.file_exists("res://world/attacks/PrototypeThunderbolt.gd"), "game world exists but strike scripts are missing"): return
        var strike = load("res://world/attacks/LightningStrike.gd").new()
        var thunder = load("res://world/attacks/PrototypeThunderbolt.gd").new()
        if not check(strike.HIT_RADIUS == 24.0 and thunder.RADIUS == 100.0 and strike.BOLT_DURATION == cue.BOLT_DURATION and strike.PULSE_DELAY == cue.PULSE_DELAY and strike.PULSE_DURATION == cue.PULSE_DURATION, "live effect timing/radii changed"): return
        print("PASS: current-game strike timing and radii")
        strike.free()
        thunder.free()
    print("PASS: anchored clock-driven bolt, miss/hit distinction, confirmed hit position, area pulse and effect timing")
    parent.queue_free()
    quit(0)
