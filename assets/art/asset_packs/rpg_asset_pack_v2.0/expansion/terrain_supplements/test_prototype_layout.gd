extends SceneTree
## In-repo integration check. Does not save or edit the game scene.
const Variation = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/RuinsWaterVariations.gd")
const PROTOTYPE := "res://world/areas/prototype/PrototypeArea.tscn"
const Replacement = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/ruins_barriers_tileset.tres")
func _initialize() -> void:
    # Standalone bundles need not include the game. Check both the raw path
    # and Godot's resource remaps so exported projects can resolve the scene.
    if not FileAccess.file_exists(PROTOTYPE) and not ResourceLoader.exists(PROTOTYPE):
        print("SKIP: Grassland Ruins game scene is absent; standalone pack has no prototype layout to verify")
        quit(0)
        return
    var packed := load(PROTOTYPE) as PackedScene
    if packed == null:
        fail("Prototype scene is present but failed to load as a PackedScene")
        return
    var area := packed.instantiate()
    if area == null:
        fail("Prototype scene could not be instantiated")
        return
    var layer := area.get_node_or_null("Walls") as TileMapLayer
    if layer == null:
        fail("Prototype scene has no Walls TileMapLayer")
        area.free()
        return
    var positions := layer.get_used_cells()
    var before := {}
    for pos in positions:
        before[pos] = [layer.get_cell_source_id(pos), layer.get_cell_atlas_coords(pos), layer.get_cell_alternative_tile(pos)]
    layer.tile_set = Replacement
    if layer.get_used_cells().size() != positions.size():
        fail("TileSet swap lost occupied cells")
        return
    var shore_result := Variation.apply_shores(layer)
    if shore_result.changed < 0 or shore_result.unsupported != 0:
        fail("Prototype water contains unsupported shore shapes")
        return
    var changed := Variation.apply_water(layer, 0)
    if changed <= 0:
        fail("Existing water cells were not varied")
        return
    for pos in positions:
        var original: Array = before[pos]
        var atlas := layer.get_cell_atlas_coords(pos)
        var old_atlas: Vector2i = original[1]
        var water_remap := old_atlas.y == 0 and old_atlas.x in [0,1,2,3] and atlas.y == 0 and atlas.x in [0,1,2,3,12,13,14,15,16,17,18,19,20,21,22,23]
        if layer.get_cell_source_id(pos) != original[0] or layer.get_cell_alternative_tile(pos) != original[2] or not (atlas == old_atlas or water_remap):
            fail("Unexpected source, atlas or alternative change at %s" % pos)
            return
    print("PASS: ",positions.size()," original positions preserved; ",shore_result.changed," shore and ",changed," water cells varied in a temporary instance")
    area.free()
    quit(0)
func fail(message: String) -> void:
    push_error(message)
    quit(1)
