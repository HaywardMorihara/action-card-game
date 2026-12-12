extends SceneTree
var completed := 0
func _initialize() -> void:
    call_deferred("run_test")
func on_complete() -> void:
    completed += 1
func fail(msg: String) -> void:
    push_error("FAIL: " + msg)
    quit(1)
func check(value: bool, msg: String) -> bool:
    if not value:
        push_error("FAIL: " + msg)
        quit(1)
    return value
func make_mat(id: String) -> Node:
    var mat = load("res://world/interactives/Playmat.tscn").instantiate()
    mat.playmat_id = id
    root.add_child(mat)
    return mat
func run_test() -> void:
    if not DirAccess.dir_exists_absolute("res://world"):
        print("SKIP save feedback: standalone asset pack has no game world")
        quit(0)
        return
    if not ResourceLoader.exists("res://world/interactives/Playmat.tscn"):
        fail("Game world exists but Playmat.tscn is missing")
        return
    if OS.get_environment("ACG_SAVE_TEST_ISOLATED") != "1":
        fail("Set ACG_SAVE_TEST_ISOLATED=1 and use fresh isolated XDG directories")
        return
    var state = root.get_node("GlobalState")
    state.save_complete.connect(on_complete)
    state.reset()
    var first = make_mat("feedback_test_a")
    var second = make_mat("feedback_test_b")
    var a = first.get_node("PlaymatOptions/SaveButton")
    var b = second.get_node("PlaymatOptions/SaveButton")
    # Isolated user data: make the save path a directory to force write failure.
    var path = ProjectSettings.globalize_path(state.save_path)
    if FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(path):
        fail("Refusing to touch an existing save path; use fresh isolated XDG data")
        return
    if DirAccess.make_dir_absolute(path) != OK:
        fail("Could not create failure fixture")
        return
    a.pressed.emit()
    if not check(completed == 0 and a.text == "Retry" and first.get_node("PlaymatOptions/SaveStatus").visible and not a.disabled and b.text == "Save" and not b.disabled, "failure emitted success, changed other mat, or blocked retry"): return
    await process_frame
    var shuffle = first.get_node("PlaymatOptions/ShuffleButton")
    var edit = first.get_node("PlaymatOptions/EditDeckButton")
    if not check(not a.get_rect().intersects(shuffle.get_rect()) and not a.get_rect().intersects(edit.get_rect()), "failure button overlaps another control"): return
    print("PASS failure: local, retry enabled, controls do not overlap")
    DirAccess.remove_absolute(path)
    a.pressed.emit()
    if not check(completed == 1 and a.text == "Saved!" and a.disabled and not first.get_node("PlaymatOptions/SaveStatus").visible and b.text == "Save" and not b.disabled, "first success changed other mat or failed"): return
    state.reset()
    state.load()
    if not check(state.last_playmat_data.playmat_id == "feedback_test_a", "first save did not persist"): return
    print("PASS first retry: success only on initiating mat; first save persisted")
    b.pressed.emit()
    if not check(completed == 2 and b.text == "Saved!" and b.disabled, "second mat could not save"): return
    state.reset()
    state.load()
    if not check(state.last_playmat_data.playmat_id == "feedback_test_b", "second save did not persist"): return
    print("PASS second mat: independent save persisted")
    first.queue_free(); second.queue_free()
    DirAccess.remove_absolute(path)
    quit(0)
