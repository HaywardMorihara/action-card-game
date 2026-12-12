extends SceneTree

# Standalone Godot physics fixture. A static wall has a gap equal to each
# documented visual opening. The actor uses Player.tscn's 5px-radius,
# 10px-high capsule and 4px downward collision-shape offset.
func _initialize() -> void:
    call_deferred("_run")

func collider_rect(body: StaticBody2D, center: Vector2, size: Vector2) -> void:
    var collider := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = size
    collider.shape = shape
    collider.position = center
    body.add_child(collider)

func _run() -> void:
    var world := Node2D.new()
    root.add_child(world)
    var wall := StaticBody2D.new()
    wall.collision_layer = 1
    world.add_child(wall)
    var actor := CharacterBody2D.new()
    actor.collision_layer = 1
    actor.collision_mask = 1
    var capsule := CapsuleShape2D.new()
    capsule.radius = 5.0
    capsule.height = 10.0
    var collider := CollisionShape2D.new()
    collider.shape = capsule
    collider.position = Vector2(0,4)
    actor.add_child(collider)
    world.add_child(actor)
    # Values are half-open x intervals in native sprite pixels.
    var openings := {"architecture inner doorway": Vector2(2,14), "gate": Vector2(16,32), "cave threshold": Vector2(13,36)}
    for name in openings:
        for child in wall.get_children(): child.free()
        var gap: Vector2 = openings[name]
        var left_width := gap.x + 32.0
        var right_width := 80.0 - gap.y
        collider_rect(wall, Vector2(-32.0 + left_width/2.0,42), Vector2(left_width,4))
        collider_rect(wall, Vector2(gap.y + right_width/2.0,42), Vector2(right_width,4))
        await physics_frame
        var mid := (gap.x + gap.y)/2.0
        actor.position = Vector2(mid,20)
        await physics_frame
        if actor.move_and_collide(Vector2(0,40),true) != null:
            push_error("Centered player cannot pass " + name)
            quit(1)
            return
        # A deliberately off-center attempt must hit the wall, proving the
        # clearance test did not accidentally omit or disable collision.
        actor.position = Vector2(gap.y - 4.0,20)
        await physics_frame
        if actor.move_and_collide(Vector2(0,40),true) == null:
            push_error("Expected side collision missing at " + name)
            quit(1)
            return
        print("PASS: %s — %.0fpx opening; centered 10px capsule passes and side collision blocks" % [name,gap.y-gap.x])
    world.queue_free()
    quit(0)
