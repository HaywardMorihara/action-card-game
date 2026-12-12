extends SceneTree

func _initialize() -> void:
    var root := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/seedling/"
    var expected := {"idle":[0.2,0.2,0.2,0.2], "move":[0.1,0.1,0.1,0.1], "attack":[0.15,0.25,0.15,0.15,0.2], "hit":[0.1,0.1,0.15], "death":[0.15,0.2,0.2,0.25,0.1]}
    var directions := ["down", "left", "right", "up"]
    var total := 0
    for variant in ["", "amber/"]:
        var r := load(root + variant + "seedling_frames.tres") as SpriteFrames
        if r == null:
            push_error("Cannot load " + variant + "seedling SpriteFrames")
            quit(1)
            return
        for row in directions.size():
            for action in expected:
                var name: String = action + "_" + directions[row]
                assert(r.has_animation(name))
                assert(r.get_animation_loop(name) == (action == "idle" or action == "move"))
                assert(r.get_frame_count(name) == expected[action].size())
                for col in expected[action].size():
                    var texture := r.get_frame_texture(name, col) as AtlasTexture
                    assert(texture != null and texture.region == Rect2(col*16,row*16,16,16))
                    assert(texture.atlas.resource_path == root + variant + "seedling_" + action + ".png")
                    assert(is_equal_approx(r.get_frame_duration(name,col)/r.get_animation_speed(name),expected[action][col]))
                    total += 1
    assert(total == 168)
    print("PASS: 40 green/amber seedling animations, 168 frames, all regions, timing and loops")
    quit(0)
