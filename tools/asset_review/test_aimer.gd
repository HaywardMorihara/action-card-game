extends SceneTree

func _initialize() -> void:
    call_deferred("run_test")

func fail(message: String) -> void:
    push_error("FAIL: " + message)
    quit(1)

func run_test() -> void:
    if DirAccess.open("res://ui") == null:
        print("SKIP: Aimer regression requires the game UI checkout")
        quit(0)
        return
    for path in ["res://ui/Aimer.tscn", "res://ui/Aimer.gd", "res://ui/aimer.png"]:
        if not FileAccess.file_exists(path):
            fail("game UI exists but required Aimer file is missing: " + path)
            return
    var scene := load("res://ui/Aimer.tscn") as PackedScene
    var aimer = scene.instantiate()
    root.add_child(aimer)
    await process_frame
    if aimer.aimer_cursor.get_size() != Vector2(25, 25) or aimer.CURSOR_HOTSPOT != Vector2(12, 12):
        fail("existing cursor size/hotspot changed"); return
    var selected: Array[Vector2] = []
    aimer.aim_finished.connect(func(point: Vector2): selected.append(point))
    var down := InputEventScreenTouch.new()
    down.index = 0
    down.position = Vector2(100, 100)
    down.pressed = true
    aimer._unhandled_input(down)
    var drag := InputEventScreenDrag.new()
    drag.index = 0
    drag.position = Vector2(120, 100)
    aimer._unhandled_input(drag)
    var up := InputEventScreenTouch.new()
    up.index = 0
    up.position = Vector2(120, 100)
    up.pressed = false
    aimer._unhandled_input(up)
    if not selected.is_empty():
        fail("touch drag selected a target"); return
    aimer._unhandled_input(down)
    up.position = down.position
    aimer._unhandled_input(up)
    if selected.size() != 1 or selected[0] != Vector2(100, 100):
        fail("touch tap did not retain the same target coordinates"); return
    print("PASS: existing cursor is 25x25 with centered hotspot; touch drag is ignored and tap targets unchanged coordinates")
    quit(0)
