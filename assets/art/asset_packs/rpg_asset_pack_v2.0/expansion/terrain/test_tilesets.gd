extends SceneTree
## Run with Godot 4.3 after importing the project; exits nonzero on failure.

const PATH := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain/"
const Terrain = preload(PATH + "TerrainAutotile.gd")
const SETS := {
    "grass_earth": "earth", "autumn_earth": "earth", "snow_earth": "earth",
    "grass_stone": "stone", "cave_stone": "stone", "water_sand": "sand",
    "water_stone": "stone", "forest_earth": "earth", "marsh_water": "marshwater",
    "water_grass": "grass", "snow_stone": "stone", "lava_cave": "cave"
}


func _initialize() -> void:
	var manifest := JSON.parse_string(FileAccess.get_file_as_string(PATH + "atlas.json")) as Dictionary
	if manifest.is_empty() or manifest.get("mask_to_atlas", {}).size() != 47:
		_fail("Atlas manifest is missing or invalid")
		return
	# Check the actual neighbor bit order and the GDScript lookup against the
	# manifest, rather than merely checking that some atlas cell exists.
	for raw_mask in range(256):
		var cells := {}
		for bit in range(8):
			if raw_mask & (1 << bit):
				cells[Terrain.OFFSETS[bit]] = true
		if Terrain.neighbor_mask(cells, Vector2i.ZERO) != raw_mask:
			_fail("Neighbor mask does not round-trip: %d" % raw_mask)
			return
		var normalized: int = Terrain.normalize(raw_mask)
		if not manifest["mask_to_atlas"].has(str(normalized)):
			_fail("Manifest does not contain normalized mask %d" % normalized)
			return
		var coords: Array = manifest["mask_to_atlas"][str(normalized)]
		for variant in range(4):
			var expected := Vector2i(int(coords[0]), int(coords[1]) + 6 * variant)
			if Terrain.atlas_coords(raw_mask, variant) != expected:
				_fail("Incorrect atlas lookup for mask %d variant %d" % [raw_mask, variant])
				return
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
		if atlas.texture == null or atlas.texture.resource_path != PATH + asset_name + ".png":
			_fail(asset_name + ": incorrect transition texture")
			return
		if ground.texture == null or ground.texture.resource_path != PATH + SETS[asset_name] + "_ground.png":
			_fail(asset_name + ": incorrect background ground texture")
			return
		if atlas.texture_region_size != Vector2i(16, 16) or ground.texture_region_size != Vector2i(16, 16):
			_fail(asset_name + ": incorrect source region size")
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
	print("PASS: twelve TileSets use the correct textures and 16px regions; all 256 neighbor masks and four variants match the manifest; cell round-trip works and collision/navigation are empty.")
	quit(0)


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
