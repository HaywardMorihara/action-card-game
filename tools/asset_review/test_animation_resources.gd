extends SceneTree

func _initialize() -> void:
	var base := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/"
	var paths := ["characters/blob_sprite_frames.tres", "characters/player_action_frames.tres", "characters/rowan_talk_frames.tres", "characters/rowan_motion_frames.tres", "characters/player_complete_frames.tres", "boss/boss_blob_frames.tres"]
	var totals := [20, 8, 4, 8, 17, 5]
	var frame_count := 0
	for i in range(paths.size()):
		var frames := load(base + paths[i]) as SpriteFrames
		if frames == null or frames.get_animation_names().size() != totals[i]:
			push_error("Animation count failed: " + paths[i]); quit(1); return
		for animation in frames.get_animation_names():
			var count := frames.get_frame_count(animation)
			if count == 0 or frames.get_animation_speed(animation) <= 0:
				push_error("Empty or untimed animation: " + animation); quit(1); return
			for j in range(count):
				var frame := frames.get_frame_texture(animation, j) as AtlasTexture
				if frame == null or frame.atlas == null or frame.region.position.x < 0 or frame.region.position.y < 0 or frame.region.end.x > frame.atlas.get_width() or frame.region.end.y > frame.atlas.get_height():
					push_error("Bad frame: " + animation); quit(1); return
				frame_count += 1
	print("PASS: 62 animations and ", frame_count, " in-bounds frames with positive timing")
	quit(0)
