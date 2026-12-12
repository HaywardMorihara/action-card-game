extends SceneTree

# An independent expected contract, transcribed from the supplied sheets and
# current game scenes. Run with Godot 4.3 after importing the project.
const BASE := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/"
const RESOURCE := BASE + "original_animations/sprite_frames.tres"
const HASHES := {
	"attacks/fireball.png": "1b07838f5ed6b26352ac84a4a7cfcbddf66efdd6f3f2c5dff76f0f3c59d45eea",
	"interactives/treasure_chest.png": "26a075cf1eed0bbe79c101c3c4815290f6bb5a577936ee86fccf60c64485ce39",
	"pickups/draw_pickup.png": "aecb8aca5d4ef292c15a65cf5f8720225feafde0426af818426de735abc4249a",
	"decoratives/christmas/hot-chocolate.png": "e00a2d4a4fe12408f7c2a883ae0d71505c1f554c6de58c51586db45e8b139026",
	"decoratives/christmas/christmas-lights.png": "b0ba2048066f37abc770fc91e0284c4c55319b792651b4a4198bea9eed2ca978",
}
# name, source, explicitly ordered Rect2s, seconds per frame, loop.
const SPECS := [
	["fireball_flying", "attacks/fireball.png", [Rect2(0,0,16,16),Rect2(16,0,16,16),Rect2(32,0,16,16),Rect2(48,0,16,16)], .05, true],
	["fireball_exploding", "attacks/fireball.png", [Rect2(64,0,16,16),Rect2(80,0,16,16),Rect2(96,0,16,16),Rect2(112,0,16,16),Rect2(128,0,16,16)], .05, false],
	["chest_closed", "interactives/treasure_chest.png", [Rect2(0,0,17,17)], 1.0, false],
	["chest_opening", "interactives/treasure_chest.png", [Rect2(0,0,17,17),Rect2(17,0,17,17)], .1, false],
	["chest_open", "interactives/treasure_chest.png", [Rect2(34,0,17,17)], 1.0, false],
	["chest_closing", "interactives/treasure_chest.png", [Rect2(34,0,17,17),Rect2(17,0,17,17)], .1, false],
	["draw_pickup_idle", "pickups/draw_pickup.png", [Rect2(0,0,16,16),Rect2(16,0,16,16),Rect2(32,0,16,16),Rect2(16,0,16,16)], .2, true],
	["hot_chocolate_idle", "decoratives/christmas/hot-chocolate.png", [Rect2(0,0,8,8),Rect2(8,0,8,8),Rect2(16,0,8,8),Rect2(24,0,8,8)], .2, true],
	["christmas_lights_idle", "decoratives/christmas/christmas-lights.png", [Rect2(0,0,16,16),Rect2(0,16,16,16),Rect2(0,32,16,16)], .5, true],
]
var failures: Array[String] = []
func check(value: bool, message: String) -> void:
	if not value:
		failures.append(message)

func _initialize() -> void:
	for path: String in HASHES:
		check(FileAccess.get_sha256(BASE + path) == HASHES[path], "supplied source hash changed: " + path)
	var frames := load(RESOURCE) as SpriteFrames
	if frames == null:
		printerr("Cannot load ", RESOURCE)
		quit(1)
		return
	var expected_names: Array[String] = []
	var total := 0
	for spec: Array in SPECS:
		var name: String = spec[0]
		expected_names.append(name)
		if not frames.has_animation(name):
			check(false, "missing animation " + name)
			continue
		var regions: Array = spec[2]
		var count := frames.get_frame_count(name)
		check(count == regions.size(), name + " frame count mismatch")
		check(frames.get_animation_loop(name) == spec[4], name + " loop mismatch")
		var speed := frames.get_animation_speed(name)
		check(speed > 0, name + " invalid speed")
		for i in range(mini(count, regions.size())):
			total += 1
			var image := frames.get_frame_texture(name, i) as AtlasTexture
			if image == null or image.atlas == null:
				check(false, "%s frame %d missing atlas" % [name,i])
				continue
			check(image.atlas.resource_path == BASE + spec[1], "%s frame %d wrong source" % [name,i])
			check(image.region == regions[i], "%s frame %d wrong region/order" % [name,i])
			var size := image.atlas.get_size()
			check(image.region.position.x >= 0 and image.region.position.y >= 0 and image.region.end.x <= size.x and image.region.end.y <= size.y, "%s frame %d out of bounds" % [name,i])
			if speed > 0:
				check(absf(frames.get_frame_duration(name,i) / speed - float(spec[3])) < .00001, "%s frame %d timing mismatch" % [name,i])
	var actual_names: Array[String] = []
	for name: StringName in frames.get_animation_names():
		actual_names.append(String(name))
	actual_names.sort()
	expected_names.sort()
	check(actual_names == expected_names, "animation names mismatch")
	for problem in failures:
		printerr("ERROR: ", problem)
	if failures.is_empty():
		print("Verified %d original animations and %d ordered frames" % [SPECS.size(),total])
		quit(0)
	else:
		printerr("%d errors" % failures.size())
		quit(1)
