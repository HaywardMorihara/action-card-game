extends SceneTree
var obtained := 0
var state: Node
var world: Node2D

func _initialize() -> void:
    call_deferred("run_test")

func fail(message: String) -> void:
    push_error("FAIL: " + message)
    quit(1)

func count() -> int:
    return int(state.trunk_data.get_all_cards_and_counts().get("fireball",0))

func on_obtained(_card) -> void:
    obtained += 1

func make_chest(chest_id: String) -> Node:
    var chest = load("res://world/interactives/TreasureChest.tscn").instantiate()
    chest.id=chest_id
    chest.card_id="fireball"
    world.add_child(chest)
    return chest

func run_test() -> void:
    # The standalone asset pack intentionally has no game world or saves.
    if DirAccess.open("res://world") == null:
        print("SKIP: chest reward test requires the game checkout")
        quit(0)
        return
    if not FileAccess.file_exists("res://world/interactives/TreasureChest.tscn"):
        fail("Game world exists but the chest scene is missing")
        return
    # This test writes user://save_data.tres. Require a caller-supplied,
    # disposable XDG_DATA_HOME and verify that Godot actually uses it.
    var expected := OS.get_environment("ACG_CHEST_TEST_DATA_DIR").simplify_path()
    var actual := ProjectSettings.globalize_path("user://").simplify_path()
    if expected.is_empty() or not actual.begins_with(expected + "/"):
        fail("Set XDG_DATA_HOME and ACG_CHEST_TEST_DATA_DIR to the same disposable directory")
        return
    state=root.get_node("GlobalState")
    var signals=root.get_node("GlobalSignals")
    signals.card_obtained.connect(on_obtained)
    world=Node2D.new();root.add_child(world)
    var gui:=CanvasLayer.new();gui.set_script(load("res://ui/GUI.gd"));root.add_child(gui)
    var playmat=load("res://world/interactives/Playmat.tscn").instantiate()
    playmat.playmat_id="candidate_test_mat";world.add_child(playmat)
    state.reset()
    var before:=count()
    # Two preexisting instances of the same saved ID and repeated presses.
    var chest=make_chest("candidate_normal")
    var stale=make_chest("candidate_normal")
    chest.position=Vector2(300,312);stale.position=Vector2(500,500)
    var player=load("res://world/player/Player.tscn").instantiate()
    player.position=Vector2(300,300);world.add_child(player)
    await physics_frame
    await physics_frame
    if not chest.get_node("OpenButton").visible:
        fail("physical chest approach did not show Open");return
    chest.get_node("OpenButton").pressed.emit()
    chest.get_node("OpenButton").pressed.emit()
    stale.get_node("OpenButton").pressed.emit()
    if count()!=before+1 or not state.treasure_chest_data.has_been_found("candidate_normal") or not stale.has_been_opened or stale.frame!=2:
        fail("normal press did not grant exactly once before animation");return
    await create_timer(2.6).timeout
    if obtained!=1 or count()!=before+1 or chest.frame!=2:
        fail("normal reveal duplicated or did not present reward");return
    playmat.get_node("PlaymatOptions/SaveButton").pressed.emit()
    state.reset();state.load()
    if count()!=before+1 or not state.treasure_chest_data.has_been_found("candidate_normal"):
        fail("normal save/reload lost reward or chest state");return
    var reloaded=make_chest("candidate_normal")
    reloaded.get_node("OpenButton").pressed.emit()
    if reloaded.frame!=2 or count()!=before+1 or obtained!=1:
        fail("loaded chest regranted reward");return
    print("PASS normal: one award, one reveal, persisted open state; same and stale-instance presses do not duplicate")
    chest.queue_free();stale.queue_free();reloaded.queue_free()
    await process_frame
    state.reset()
    before=count()
    var early=make_chest("candidate_early")
    early.get_node("OpenButton").pressed.emit()
    if count()!=before+1:
        fail("reward missing before the first await");return
    # Real Playmat button saves synchronously while opening/reveal is pending.
    playmat.get_node("PlaymatOptions/SaveButton").pressed.emit()
    state.reset();state.load()
    if count()!=before+1 or not state.treasure_chest_data.has_been_found("candidate_early"):
        fail("save during animation restored found chest without reward");return
    var early_reloaded=make_chest("candidate_early")
    early_reloaded.get_node("OpenButton").pressed.emit()
    early.get_node("OpenButton").pressed.emit()
    await create_timer(2.6).timeout
    if count()!=before+1 or obtained!=2 or early_reloaded.frame!=2:
        fail("in-flight reveal or post-load press duplicated reward");return
    print("PASS early save: save during opening restores ownership, in-flight reveal and reload do not duplicate")
    early.queue_free();early_reloaded.queue_free()
    await process_frame
    state.reset()
    before=count()
    var reveal=make_chest("candidate_reveal")
    reveal.get_node("OpenButton").pressed.emit()
    await create_timer(0.35).timeout
    if obtained!=3 or gui.get_child_count()!=1 or count()!=before+1:
        fail("reward reveal did not start or ownership missing");return
    # Use real SaveButton while the GUI's two-second reveal remains in flight.
    playmat._exit_interaction();playmat._interaction()
    playmat.get_node("PlaymatOptions/SaveButton").pressed.emit()
    state.reset();state.load()
    if count()!=before+1 or not state.treasure_chest_data.has_been_found("candidate_reveal"):
        fail("save during reveal lost reward or found state");return
    var reveal_reloaded=make_chest("candidate_reveal")
    reveal_reloaded.get_node("OpenButton").pressed.emit()
    await create_timer(2.3).timeout
    if count()!=before+1 or obtained!=3 or reveal_reloaded.frame!=2:
        fail("in-flight GUI reveal or reopened chest duplicated reward");return
    print("PASS reveal save: actual GUI showing reward, save/reload preserves one card and found state")
    gui.queue_free();world.queue_free();quit(0)
