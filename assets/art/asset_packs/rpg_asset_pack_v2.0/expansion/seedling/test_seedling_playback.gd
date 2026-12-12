extends SceneTree
## Optional runtime check: exercises actual one-shots, not just metadata.
var events: Array[int] = []

func _initialize() -> void:
    call_deferred("run")

func record(actor: AnimatedSprite2D) -> void:
    events.append(actor.frame)

func run() -> void:
    var base := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/seedling/"
    var actor := AnimatedSprite2D.new()
    root.add_child(actor)
    actor.frame_changed.connect(record.bind(actor))
    var watchdog := create_timer(8.0)
    watchdog.timeout.connect(func(): push_error("Seedling playback timed out"); quit(1))
    for variant in ["", "amber/"]:
        actor.sprite_frames = load(base + variant + "seedling_frames.tres") as SpriteFrames
        if actor.sprite_frames == null:
            push_error("Could not load " + variant + "seedling resource")
            quit(1)
            return
        for action in ["hit_down", "death_down"]:
            events.clear()
            var start := Time.get_ticks_msec()
            actor.play(action)
            await actor.animation_finished
            var seconds := (Time.get_ticks_msec() - start) / 1000.0
            var expected := [1, 2] if action == "hit_down" else [1, 2, 3, 4]
            var actual: Array[int] = []
            for index in events:
                if index > 0 and (actual.is_empty() or actual.back() != index):
                    actual.append(index)
            var minimum := 0.2 if action == "hit_down" else 0.6
            var maximum := 1.2 if action == "hit_down" else 1.8
            if actual != expected or seconds < minimum or seconds > maximum:
                push_error("Unexpected %s%s playback: %s in %.3fs" % [variant, action, actual, seconds])
                quit(1)
                return
            print("PASS: ", variant if variant != "" else "green/", action, " frames ", actual, " finished in ", seconds, "s")
    actor.queue_free()
    quit(0)
