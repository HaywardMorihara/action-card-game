extends SceneTree
const BASE := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/interactive_states/"
func _initialize() -> void:
    call_deferred("_run")
func _run() -> void:
    var manifest := JSON.new()
    var file := FileAccess.open(BASE + "manifest.json", FileAccess.READ)
    if file == null or manifest.parse(file.get_as_text()) != OK:
        push_error("Cannot read interactive states manifest")
        quit(1)
        return
    var frames := load(BASE + "sprite_frames.tres") as SpriteFrames
    if frames == null or frames.get_animation_names().size() != manifest.data["sets"].size():
        push_error("Missing SpriteFrames or wrong animation count")
        quit(1)
        return
    for item in manifest.data["sets"]:
        var name: String = item["name"]
        if not frames.has_animation(name) or frames.get_frame_count(name) != int(item["frames"]) or frames.get_animation_loop(name) != bool(item["loop"]) or abs(frames.get_animation_speed(name) - 1.0 / float(item["seconds"])) > 0.0001:
            push_error("Wrong animation properties: " + name)
            quit(1)
            return
        var w := int(item["size"][0])
        var h := int(item["size"][1])
        for i in range(int(item["frames"])):
            var expected_duration := float(item["durations"][i]) if item.has("durations") else 1.0
            var frame := frames.get_frame_texture(name,i) as AtlasTexture
            if frame == null or frame.atlas == null or frame.atlas.resource_path != BASE + item["sheet"] + ".png" or frame.region != Rect2(i*w,0,w,h) or abs(frames.get_frame_duration(name,i) - expected_duration) > 0.0001:
                push_error("Wrong source region for %s frame %d" % [name,i])
                quit(1)
                return
    print("PASS: five interactive animations, source regions, timings and loop flags")
    quit(0)
