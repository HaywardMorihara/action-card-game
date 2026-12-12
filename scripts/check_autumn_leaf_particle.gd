extends SceneTree
const TEXTURE := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/game_layouts/autumn_leaves_particle.png"
const AREA := "res://world/areas/autumn/AutumnArea.tscn"

func _initialize() -> void:
    call_deferred("run_test")

func fail(message: String) -> void:
    push_error(message)
    quit(1)

func run_test() -> void:
    var replacement := load(TEXTURE) as Texture2D
    if replacement == null or replacement.get_size() != Vector2(8,8):
        fail("Missing or incorrectly sized reconstructed leaf texture")
        return
    if DirAccess.open("res://world") == null:
        print("SKIP: AutumnArea particle configuration (game world absent)")
        quit(0)
        return
    if not FileAccess.file_exists(AREA):
        fail("Game world exists but AutumnArea.tscn is missing")
        return
    var scene = load(AREA).instantiate()
    var particles := scene.get_node_or_null("Player/FallingLeavesParticles") as GPUParticles2D
    if particles == null:
        fail("AutumnArea leaf particle node missing")
        return
    var mat := particles.material as CanvasItemMaterial
    if mat == null or not mat.particles_animation or mat.particles_anim_h_frames != 4 or mat.particles_anim_v_frames != 1:
        fail("AutumnArea no longer uses four horizontal particle frames")
        return
    var old_texture := particles.texture
    if old_texture == null or old_texture.get_size() != replacement.get_size():
        fail("Game leaf texture has incompatible dimensions")
        return
    var old_image := old_texture.get_image()
    var new_image := replacement.get_image()
    for y in range(8):
        for x in range(8):
            if old_image.get_pixel(x,y) != new_image.get_pixel(x,y):
                fail("Imported particle textures differ at (%d,%d)" % [x,y])
                return
    var amount := particles.amount
    var lifetime := particles.lifetime
    var process_material := particles.process_material
    particles.texture = replacement
    if particles.amount != amount or particles.lifetime != lifetime or particles.process_material != process_material or particles.material != mat:
        fail("Texture assignment unexpectedly changed particle settings")
        return
    scene.free()
    print("PASS: current AutumnArea accepts exact 8x8 texture in four 2x8 frames without changing particle settings")
    quit(0)
