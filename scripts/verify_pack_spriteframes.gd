extends SceneTree

# Run after a Godot 4.3 import:
# godot --headless --path . --script res://scripts/verify_pack_spriteframes.gd
const MANIFEST := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/sprite_frames_manifest.json"
var failures: Array[String] = []

func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _initialize() -> void:
	var file := FileAccess.open(MANIFEST, FileAccess.READ)
	if file == null:
		printerr("Cannot read manifest: ", MANIFEST)
		quit(1)
		return
	var manifest: Variant = JSON.parse_string(file.get_as_text())
	if not manifest is Dictionary:
		printerr("Invalid manifest: ", MANIFEST)
		quit(1)
		return
	var root: String = "res://" + manifest["pack"]
	var animation_count := 0
	var frame_count := 0
	for category: String in manifest["sets"]:
		var resource_path := root + "/" + category + "/sprite_frames.tres"
		var sprite_frames: SpriteFrames = load(resource_path) as SpriteFrames
		if sprite_frames == null:
			check(false, "Cannot load " + resource_path)
			continue
		var expected_names: Array[String] = []
		for entry: Dictionary in manifest["sets"][category]:
			var name: String = entry["name"]
			expected_names.append(name)
			if not sprite_frames.has_animation(name):
				check(false, "%s missing animation %s" % [category, name])
				continue
			animation_count += 1
			var indices: Array = entry["indices"]
			var actual_count := sprite_frames.get_frame_count(name)
			check(actual_count == indices.size(), "%s/%s frame count %d != %d" % [category,name,actual_count,indices.size()])
			check(sprite_frames.get_animation_loop(name) == entry["loop"], "%s/%s loop mismatch" % [category,name])
			var fps := sprite_frames.get_animation_speed(name)
			check(fps > 0.0, "%s/%s has invalid speed" % [category,name])
			for i in range(mini(actual_count, indices.size())):
				frame_count += 1
				var texture := sprite_frames.get_frame_texture(name,i) as AtlasTexture
				if texture == null or texture.atlas == null:
					check(false, "%s/%s frame %d missing atlas" % [category,name,i])
					continue
				var size: int = int(entry["size"])
				var expected_region := Rect2(int(indices[i])*size,0,size,size)
				check(texture.region == expected_region, "%s/%s frame %d wrong region" % [category,name,i])
				var expected_path: String = root + "/" + category + "/" + entry["sheet"] + ".png"
				check(texture.atlas.resource_path == expected_path, "%s/%s frame %d wrong texture" % [category,name,i])
				var texture_size := texture.atlas.get_size()
				check(texture.region.position.x >= 0 and texture.region.position.y >= 0 and texture.region.end.x <= texture_size.x and texture.region.end.y <= texture_size.y, "%s/%s frame %d outside texture" % [category,name,i])
				if fps > 0.0:
					var actual_seconds := sprite_frames.get_frame_duration(name,i) / fps
					check(absf(actual_seconds - float(entry["seconds"])) < 0.00001, "%s/%s frame %d duration mismatch" % [category,name,i])
		var actual_names: Array[String] = []
		for name: StringName in sprite_frames.get_animation_names():
			actual_names.append(String(name))
		actual_names.sort()
		expected_names.sort()
		check(actual_names == expected_names, "%s animation names differ from manifest" % category)
	for problem in failures:
		printerr("ERROR: ",problem)
	if failures.is_empty():
		print("Verified %d animations and %d frames in four SpriteFrames resources" % [animation_count,frame_count])
		quit(0)
	else:
		printerr("%d errors" % failures.size())
		quit(1)
