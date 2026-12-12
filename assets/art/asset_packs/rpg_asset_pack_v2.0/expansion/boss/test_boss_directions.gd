extends SceneTree

func _initialize() -> void:
    var base := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/boss/"
    var all := load(base + "boss_directional_frames.tres") as SpriteFrames
    var previous := load(base + "boss_blob_frames.tres") as SpriteFrames
    assert(all != null and previous != null)
    var counts := {"idle":4,"move":4,"attack":5,"hit":3,"death":5}
    var side_counts := {"idle":4,"move":17,"attack":5,"hit":3,"death":5}
    var total := 0
    for action in counts:
        for direction in ["down","left","right","up"]:
            var name: String = action + "_" + direction
            var is_side: bool = direction in ["left","right"]
            var count: int = side_counts[action] if is_side else counts[action]
            assert(all.has_animation(name) and all.get_frame_count(name) == count)
            total += count
            assert(all.get_animation_loop(name) == (action == "idle" or action == "move"))
            for i in count:
                var t := all.get_frame_texture(name,i) as AtlasTexture
                assert(t != null and t.get_size() == Vector2(80,80))
                if is_side:
                    var old := previous.get_frame_texture(action,i) as AtlasTexture
                    assert(old != null and t.atlas.resource_path == old.atlas.resource_path and t.region == old.region)
                    assert(is_equal_approx(all.get_frame_duration(name,i)/all.get_animation_speed(name),previous.get_frame_duration(action,i)/previous.get_animation_speed(action)))
                else:
                    assert(t.atlas.resource_path == base + "boss_vertical_" + action + ".png")
                    assert(t.region == Rect2(i*80,0 if direction == "down" else 80,80,80))
    assert(total == 110)
    var actor := (load(base + "boss_facing.gd") as Script).new() as AnimatedSprite2D
    actor.sprite_frames = all
    root.add_child(actor)
    actor.play_facing("idle",Vector2.LEFT)
    assert(actor.animation == "idle_left" and actor.flip_h and not actor.requires_external_shadow())
    actor.play_facing("attack",Vector2.RIGHT)
    assert(actor.animation == "attack_right" and not actor.flip_h and actor.requires_external_shadow())
    actor.play_facing("idle",Vector2.UP)
    assert(actor.animation == "idle_up" and not actor.flip_h and actor.requires_external_shadow())
    actor.play_facing("move",Vector2(1,1))
    assert(actor.animation == "move_down" and not actor.flip_h)
    actor.play_facing("hit",Vector2.ZERO)
    assert(actor.animation == "hit_down" and actor.requires_external_shadow())
    actor.play_facing("death",Vector2.LEFT)
    actor.frame = all.get_frame_count("death_left") - 1
    assert(not actor.requires_external_shadow())
    actor.queue_free()
    print("PASS: 20 directional boss animations, 110 frames; side parity, directional selection and shadow policy")
    quit(0)
