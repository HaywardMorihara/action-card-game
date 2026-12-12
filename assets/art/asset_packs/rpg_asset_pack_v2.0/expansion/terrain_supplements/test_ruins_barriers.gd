extends SceneTree
## Test with Godot 4.3 after the project has been imported.
const Variations = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/RuinsWaterVariations.gd")
const PATH := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/"
func _initialize() -> void:
    var tiles := load(PATH + "ruins_barriers_tileset.tres") as TileSet
    if tiles == null or tiles.tile_size != Vector2i(16, 16) or tiles.get_source_count() != 1 or not tiles.has_source(0):
        fail("Expected one 16px atlas at source ID 0")
        return
    if tiles.get_physics_layers_count() != 1 or tiles.get_physics_layer_collision_layer(0) != 4 or tiles.get_physics_layer_collision_mask(0) != 0:
        fail("Collision layer/mask do not match original prototype resource")
        return
    var atlas := tiles.get_source(0) as TileSetAtlasSource
    if atlas == null or atlas.texture == null or atlas.texture.resource_path != PATH + "ruins_barriers.png" or atlas.texture_region_size != Vector2i(16,16) or atlas.get_tiles_count() != 20:
        fail("Atlas texture, region size or cell count is incorrect")
        return
    for i in range(20):
        var pos := Vector2i(i, 0)
        if not atlas.has_tile(pos):
            fail("Missing atlas cell %d" % i)
            return
        var data := atlas.get_tile_data(pos, 0)
        if data.get_collision_polygons_count(0) != 1:
            fail("Expected one collision polygon at cell %d" % i)
            return
        var poly := data.get_collision_polygon_points(0, 0)
        if poly != PackedVector2Array([Vector2(-8,-8), Vector2(8,-8), Vector2(8,8), Vector2(-8,8)]):
            fail("Incorrect collision polygon at cell %d" % i)
            return
    var layer := TileMapLayer.new()
    layer.tile_set = tiles
    root.add_child(layer)
    for i in range(12):
        layer.set_cell(Vector2i(i,0),0,Vector2i(i,0))
        if layer.get_cell_source_id(Vector2i(i,0)) != 0 or layer.get_cell_atlas_coords(Vector2i(i,0)) != Vector2i(i,0):
            fail("Existing map coordinate round-trip failed at %d" % i)
            return
    # A 20x20 field includes negative cells. Helper may change only source 0,
    # slot 0 to slots 17–19; it must leave every other source coordinate and
    # all 400 occupied positions untouched and be idempotent.
    layer.clear()
    for y in range(-10, 10):
        for x in range(-10, 10):
            layer.set_cell(Vector2i(x,y),0,Vector2i.ZERO)
    layer.set_cell(Vector2i(20,20),0,Vector2i(1,0))
    var count: int = Variations.apply_water(layer, 17)
    if count <= 0 or count >= 400 or layer.get_used_cells().size() != 401:
        fail("Unexpected ripple distribution or changed cell occupancy")
        return
    for y in range(-10,10):
        for x in range(-10,10):
            var p := Vector2i(x,y)
            var at := layer.get_cell_atlas_coords(p)
            if layer.get_cell_source_id(p) != 0 or at.y != 0 or not (at.x == 0 or at.x >= 17 and at.x <= 19):
                fail("Variation modified an unexpected source or atlas cell")
                return
    if layer.get_cell_atlas_coords(Vector2i(20,20)) != Vector2i(1,0) or Variations.apply_water(layer,17) != 0:
        fail("Shoreline changed or variation is not idempotent")
        return
    layer.free()
    print("PASS: prototype cells 0–11 preserved; 20 fully blocking cells; stable ripple helper preserves positions, sources and shores")
    quit(0)
func fail(message: String) -> void:
    push_error(message)
    quit(1)
