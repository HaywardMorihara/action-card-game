extends SceneTree

func _initialize() -> void:
    call_deferred("run")

func run() -> void:
    var base := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/"
    var pickup := Sprite2D.new()
    pickup.texture = load(base + "pickups/draw_pickup.png")
    pickup.hframes = 3
    root.add_child(pickup)
    var overlay := (load(base + "expansion/pickup_feedback/DrawLabelDark.tscn") as PackedScene).instantiate() as Sprite2D
    pickup.add_child(overlay)
    if not overlay.centered or overlay.position != Vector2.ZERO or overlay.texture.get_size() != Vector2(16,16):
        push_error("Overlay is not aligned with the original centered pickup")
        quit(1)
        return
    var src := pickup.texture.get_image()
    var cover := overlay.texture.get_image()
    var gold := Color8(255,231,98,255)
    var brown := Color8(116,63,57,255)
    for frame in 3:
        pickup.frame=frame
        for y in 16:
            for x in 16:
                var under := src.get_pixel(frame*16+x,y)
                var over := cover.get_pixel(x,y)
                var should_cover := y<4 and under.is_equal_approx(gold)
                if should_cover != over.is_equal_approx(brown):
                    push_error("Overlay mismatch in frame %d at (%d,%d)" % [frame,x,y])
                    quit(1)
                    return
                if not should_cover and not is_zero_approx(over.a):
                    push_error("Overlay touches non-letter pixel")
                    quit(1)
                    return
    print("PASS: centered overlay covers original glyph exactly for all three pickup frames")
    pickup.queue_free()
    quit(0)
