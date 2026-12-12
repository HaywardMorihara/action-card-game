extends SceneTree
const PATH := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/interior_boundaries/"
func _initialize() -> void:
    var tiles := load(PATH + "InteriorBoundariesTileSet.tres") as TileSet
    if tiles == null or tiles.tile_size != Vector2i(16,16) or tiles.get_source_count() != 1 or not tiles.has_source(0):
        fail("Expected one 16px atlas at source 0")
        return
    if tiles.get_physics_layers_count() != 0 or tiles.get_navigation_layers_count() != 0:
        fail("Visual fixture must not silently create physics or navigation")
        return
    var atlas := tiles.get_source(0) as TileSetAtlasSource
    if atlas == null or atlas.texture == null or atlas.texture.resource_path != PATH + "interior_boundaries.png" or atlas.texture_region_size != Vector2i(16,16) or atlas.get_tiles_count() != 15:
        fail("Atlas texture, cell size or tile count is incorrect")
        return
    var layer := TileMapLayer.new()
    layer.tile_set = tiles
    root.add_child(layer)
    for i in range(15):
        var coord := Vector2i(i % 8, i / 8)
        if not atlas.has_tile(coord):
            fail("Missing documented cell %d" % i)
            return
        layer.set_cell(Vector2i(i,0),0,coord)
        if layer.get_cell_atlas_coords(Vector2i(i,0)) != coord:
            fail("TileMap coordinate did not round-trip")
            return
    if atlas.has_tile(Vector2i(7,1)):
        fail("The unused final atlas cell must not be configured")
        return
    layer.free()
    print("PASS: 15 documented cells, 16px atlas and no implicit collision/navigation")
    quit(0)
func fail(message: String) -> void:
    push_error(message)
    quit(1)
