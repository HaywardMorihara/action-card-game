extends SceneTree
## In-repo integration check. It never saves or edits the Home scene.
const HOME := "res://world/areas/starting_area/buildings/HomeArea.tscn"
const Fixture = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/interior_boundaries/HomeVisualFixture.gd")
func _initialize() -> void:
    call_deferred("run")
func run() -> void:
    if not FileAccess.file_exists(HOME) and not ResourceLoader.exists(HOME):
        print("SKIP: Home game scene is absent; standalone pack has no live room to verify")
        quit(0)
        return
    var state := root.get_node_or_null("GlobalState")
    var access := root.get_node_or_null("GlobalAccess")
    var signals := root.get_node_or_null("GlobalSignals")
    if state == null or access == null or signals == null:
        fail("Home integration check requires the game autoloads")
        return
    var packed := load(HOME) as PackedScene
    if packed == null:
        fail("Home scene is present but cannot be loaded")
        return
    state.last_playmat_data.playmat_id = ""
    var area := packed.instantiate() as Node2D
    if area == null or not area.has_node("Walls") or not area.has_node("Player") or not area.has_node("AreaTransitions/AreaTransition"):
        fail("Home scene is present but lacks the expected player, walls or exit")
        if area != null:
            area.free()
        return
    root.add_child(area)
    Fixture.apply(area)
    await create_timer(0.2).timeout
    var player := area.get_node_or_null("Player") as CharacterBody2D
    var walls := area.get_node_or_null("Walls") as TileMapLayer
    var exit := area.get_node_or_null("AreaTransitions/AreaTransition") as Area2D
    if player == null or walls == null or exit == null or walls.visible or walls.get_used_cells().size() != 86:
        fail("Expected actual player, invisible original walls and exit trigger")
        return
    player.set_physics_process(false)
    player.global_position = Vector2(-80,-64)
    await physics_frame
    var hit := player.move_and_collide(Vector2(-50,0),true)
    if hit == null or hit.get_collider() != walls:
        fail("The original west-wall collider did not block the player")
        return
    hit = null
    var requested: Array = []
    var capture := func(scene: PackedScene, target: String): requested.append([scene.resource_path,target])
    signals.transition_to.connect(capture)
    player.global_position = Vector2(0,-30)
    await physics_frame
    player.set_physics_process(true)
    Input.action_press("move_down")
    var steps := 0
    while requested.is_empty() and steps < 120:
        await physics_frame
        steps += 1
    Input.action_release("move_down")
    if requested.is_empty() or requested[0][1] != "home_entrance" or requested[0][0] != "res://world/areas/starting_area/StartingArea.tscn":
        fail("The actual player did not request the village transition")
        return
    signals.transition_to.disconnect(capture)
    access.world = null
    area.queue_free()
    await process_frame
    print("PASS: actual Home wall collision retained; player reaches its village exit trigger")
    quit(0)
func fail(message: String) -> void:
    Input.action_release("move_down")
    push_error(message)
    quit(1)
