extends SceneTree
## Verify the showcase's selector, facing, legacy boss frames and shadow policy.

const EXP := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/"
const NAMES := ["blob", "seedling", "boss"]
const ACTIONS := ["idle", "move", "attack", "hit", "death"]
const DIRECTIONS := ["down", "left", "right", "up"]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var scene = load("res://tools/asset_showcase/AssetShowcase.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	# Exercise the same selector used by the on-screen button and E key.
	for expected in range(3):
		if scene.enemy_index != expected or scene.enemy_button.text != "Enemy: " + NAMES[expected]:
			_fail("Enemy selector or label mismatch")
			return
		scene._toggle_enemy()
	if scene.enemy_index != 0:
		_fail("Enemy selector did not wrap")
		return
	var sprites: Array[AnimatedSprite2D] = [scene.blob, scene.seedling, scene.boss]
	var shadows: Array[Sprite2D] = [scene.blob_shadow, scene.seedling_shadow, scene.boss_shadow]
	for enemy in range(3):
		for action in range(5):
			for direction in range(4):
				scene.enemy_index = enemy
				scene.action_index = action
				scene.direction_index = direction
				scene._play_enemy()
				var actor := sprites[enemy]
				var clip := StringName(ACTIONS[action] + "_" + DIRECTIONS[direction])
				if actor.animation != clip or not actor.sprite_frames.has_animation(clip):
					_fail("Wrong clip: %s %s" % [NAMES[enemy], clip])
					return
				for i in range(3):
					if sprites[i].visible != (i == enemy):
						_fail("Wrong visible actor")
						return
				if enemy == 2 and actor.flip_h != (direction == 1):
					_fail("Boss side mirroring not reset correctly")
					return
				var expected_shadow := not (enemy == 2 and direction in [1, 2] and action in [0, 1])
				if shadows[enemy].visible != expected_shadow:
					_fail("Wrong starting shadow: %s %s" % [NAMES[enemy], clip])
					return
				if action == 4:
					actor.frame = actor.sprite_frames.get_frame_count(clip) - 1
					if shadows[enemy].visible:
						_fail("Floating shadow on transparent death frame: %s %s" % [NAMES[enemy], clip])
						return
	var old := load(EXP + "boss/boss_blob_frames.tres") as SpriteFrames
	var current: SpriteFrames = scene.boss.sprite_frames
	for action in ACTIONS:
		for direction in ["left", "right"]:
			var clip := StringName(action + "_" + direction)
			if current.get_frame_count(clip) != old.get_frame_count(action):
				_fail("Legacy boss side frame count changed: " + clip)
				return
			for i in range(old.get_frame_count(action)):
				var before := old.get_frame_texture(action, i) as AtlasTexture
				var after := current.get_frame_texture(clip, i) as AtlasTexture
				if before == null or after == null or before.atlas.resource_path != after.atlas.resource_path or before.region != after.region:
					_fail("Legacy boss side frame changed: %s %d" % [clip, i])
					return
	print("PASS: selector cycle, 60 action/facing combinations, boss mirroring and legacy frames, and transparent-death shadow timing")
	scene.queue_free()
	quit(0)


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
