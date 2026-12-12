extends SceneTree
## Run with Godot 4.3 after importing the project; exits nonzero on failure.

const PATH := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain/"
const Terrain = preload(PATH + "TerrainAutotile.gd")
const SETS := ["grass_earth", "autumn_earth", "snow_earth", "grass_stone", "cave_stone", "water_sand", "water_stone", "forest_earth", "marsh_water", "water_grass", "snow_stone", "lava_cave"]


func _initialize() -> void:
	for asset_name in SETS:
		var tile_set := load(PATH + asset_name + "_tileset.tres") as TileSet
		if tile_set == null or tile_set.tile_size != Vector2i(16, 16):
			_fail(asset_name + ": failed to load a 16px TileSet")
			return
		if tile_set.get_source_count() != 2 or not tile_set.has_source(0) or not tile_set.has_source(1):
			_fail(asset_name + ": expected transition source 0 and ground source 1")
			return
		var atlas := tile_set.get_source(0) as TileSetAtlasSource
		var ground := tile_set.get_source(1) as TileSetAtlasSource
		if atlas == null or ground == null or atlas.get_tiles_count() != 188 or ground.get_tiles_count() != 4:
			_fail(asset_name + ": unexpected source type or cell count")
			return
		if tile_set.get_physics_layers_count() != 0 or tile_set.get_navigation_layers_count() != 0:
			_fail(asset_name + ": unexpected collision or navigation layers")
			return
		for variant in range(4):
			if atlas.has_tile(Vector2i(7, 5 + 6 * variant)):
				_fail(asset_name + ": unused atlas cell was configured")
				return
			if not ground.has_tile(Vector2i(variant, 0)):
				_fail(asset_name + ": missing ground variant")
				return
			for raw_mask in range(256):
				var coord: Vector2i = Terrain.atlas_coords(raw_mask, variant)
				if not atlas.has_tile(coord):
					_fail(asset_name + ": missing mask %d variant %d at %s" % [raw_mask, variant, coord])
					return
		var layer := TileMapLayer.new()
		layer.tile_set = tile_set
		root.add_child(layer)
		var expected: Vector2i = Terrain.atlas_coords(255, 2)
		layer.set_cell(Vector2i(3, 4), 0, expected)
		layer.set_cell(Vector2i(4, 4), 1, Vector2i(3, 0))
		if layer.get_cell_source_id(Vector2i(3, 4)) != 0 or layer.get_cell_atlas_coords(Vector2i(3, 4)) != expected or layer.get_cell_source_id(Vector2i(4, 4)) != 1:
			_fail(asset_name + ": TileMapLayer cell round-trip failed")
			return
		layer.free()
	print("PASS: twelve TileSets, 188 transition cells + four ground cells each; all 256 masks and four variants resolve, with no collision/navigation.")
	quit(0)


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
