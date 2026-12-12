extends SceneTree
## Integration checks for the isolated acceptance scene. Run after import.

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var scene = load("res://tools/asset_playground/AssetPlayground.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	await physics_frame
	if scene.floor_layer.get_used_cells().size() != 360 or not scene.actors.y_sort_enabled:
		_fail("TileMap floor or y-sorted actors were not created")
		return
	# Village facade extends from x=64..112, y=96..128. Verify a
	# real CharacterBody2D collision, rather than inspecting shape metadata.
	scene.player.position = Vector2(90, 145)
	await physics_frame
	var collision = scene.player.move_and_collide(Vector2(0, -60))
	if collision == null or scene.player.position.y < 120:
		_fail("Player did not collide with the village facade")
		return
	# Cross the right-hand boundary twice, then return left.
	scene.player.position = Vector2(470, 140)
	scene._check_exit()
	if scene.room_index != 1 or scene.player.position.x != 16:
		_fail("Village to cave transition failed")
		return
	scene.player.position = Vector2(470, 140)
	scene._check_exit()
	if scene.room_index != 2:
		_fail("Cave to ruins transition failed")
		return
	scene.player.position = Vector2(10, 140)
	scene._check_exit()
	if scene.room_index != 1 or scene.player.position.x != 464:
		_fail("Return transition failed")
		return
	await physics_frame
	scene.player.position = Vector2(235, 190)
	scene._interact()
	if not scene.cache_open or scene.cache.animation != &"cache_opening":
		_fail("Cache did not begin opening")
		return
	await create_timer(1.1).timeout
	if not scene.reward.visible or scene.reward.animation != &"reward_new_card":
		_fail("Cache did not show new-card reward")
		return
	scene.player.position = Vector2(280, 135)
	scene._cast()
	if not scene.is_casting or scene.blob.animation != &"hit_down" or scene.effect.animation != &"hit_impact":
		_fail("Cast did not trigger the player, blob and impact frames")
		return
	scene._toggle_collision()
	if not scene.show_collision or not scene.debug_overlay.visible:
		_fail("Collision overlay did not turn on")
		return
	await create_timer(0.8).timeout
	if scene.is_casting or scene.effect.visible:
		_fail("One-shot cast or impact failed to finish")
		return
	scene.player.position = Vector2(275, 135)
	scene.blob_cooldown = 0.0
	scene._update_blob(0.0)
	if not scene.telegraph.visible or scene.telegraph.position == scene.blob.position or scene.status_label.text != "Blob attack: warning ring":
		_fail("Blob warning cue did not become visible beside the actor")
		return
	await create_timer(0.9).timeout
	if scene.telegraph.visible or scene.status_label.text != "Attack complete":
		_fail("Blob warning cue or status did not clear")
		return
	print("PASS: actual TileMaps, physics collision, three-room transitions, cache, reward, cast, hit, warning and collision overlay")
	scene.queue_free()
	quit(0)


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
