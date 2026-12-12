extends SceneTree
const TEXTURE := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/ambient/snow_particle_16.png"
const AREA := "res://world/areas/christmas/ChristmasArea.tscn"

func _initialize() -> void:
    call_deferred("run_test")

func fail(message: String) -> void:
    push_error(message)
    quit(1)

func run_test() -> void:
    var replacement := load(TEXTURE) as Texture2D
    if replacement == null or replacement.get_size() != Vector2(16,16):
        fail("Missing or incorrectly sized snow particle texture")
        return
    if replacement.get_image().get_used_rect() != Rect2i(7,7,2,2):
        fail("Snow particle no longer has the centered 2x2 footprint")
        return
    if DirAccess.open("res://world") == null:
        print("SKIP: ChristmasArea particle configuration (game world absent)")
        quit(0)
        return
    if not FileAccess.file_exists(AREA):
        fail("Game world exists but ChristmasArea.tscn is missing")
        return
    var scene = load(AREA).instantiate()
    var particles := scene.get_node_or_null("Player/FallingSnowParticles") as GPUParticles2D
    if particles == null or particles.texture == null or particles.texture.get_size() != Vector2(16,16):
        fail("ChristmasArea particle node or 16x16 source missing")
        return
    var material := particles.process_material as ParticleProcessMaterial
    if material == null or material.angular_velocity_min >= 0.0 or material.angular_velocity_max <= 0.0:
        fail("ChristmasArea particle rotation configuration changed")
        return
    var amount := particles.amount
    var lifetime := particles.lifetime
    var preprocess := particles.preprocess
    var canvas_material := particles.material
    particles.texture = replacement
    if particles.amount != amount or particles.lifetime != lifetime or particles.preprocess != preprocess or particles.process_material != material or particles.material != canvas_material:
        fail("Texture assignment unexpectedly changed particle settings")
        return
    scene.free()
    print("PASS: ChristmasArea accepts 16x16 centered particle with existing density, lifetime, material and rotation settings")
    quit(0)
