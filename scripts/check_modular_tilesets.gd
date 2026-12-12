extends SceneTree

const MANIFEST := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/architecture/tileset_manifest.json"

func _initialize() -> void:
    call_deferred("_run")

func fail(message: String) -> void:
    push_error(message)
    quit(1)

func _run() -> void:
    var json := JSON.new()
    var file := FileAccess.open(MANIFEST, FileAccess.READ)
    if file == null or json.parse(file.get_as_text()) != OK:
        fail("Unable to read TileSet manifest")
        return
    var manifest: Dictionary = json.data
    for spec in manifest["tilesets"]:
        var path: String = spec["resource"]
        var ts := load(path) as TileSet
        if ts == null:
            fail("Unable to load " + path)
            return
        if ts.tile_size != Vector2i(16,16) or ts.get_physics_layers_count() != 0 or ts.get_navigation_layers_count() != 0:
            fail("Unexpected tile size, collision, or navigation: " + path)
            return
        if ts.get_source_count() != spec["sources"].size():
            fail("Wrong source count: " + path)
            return
        var tilemap := TileMap.new()
        tilemap.tile_set = ts
        var checked := 0
        for entry in spec["sources"]:
            var sid := int(entry["id"])
            if not ts.has_source(sid):
                fail("Missing source %d in %s" % [sid,path])
                return
            var src := ts.get_source(sid) as TileSetAtlasSource
            if src == null or src.texture == null or src.texture.resource_path != entry["texture"]:
                fail("Wrong texture on source %d in %s" % [sid,path])
                return
            if src.texture_region_size != Vector2i(16,16) or src.get_tiles_count() != entry["cells"].size():
                fail("Wrong atlas region size or tile count on source %d" % sid)
                return
            var image := src.texture.get_image()
            for item in entry["cells"]:
                var atlas := Vector2i(int(item[0]),int(item[1]))
                if not src.has_tile(atlas) or src.get_tile_size_in_atlas(atlas) != Vector2i.ONE:
                    fail("Missing atlas tile %s on source %d" % [atlas,sid])
                    return
                var region := src.get_tile_texture_region(atlas)
                if region != Rect2i(atlas * 16, Vector2i(16,16)):
                    fail("Wrong texture region %s on source %d" % [atlas,sid])
                    return
                var visible := false
                for yy in range(region.position.y,region.end.y):
                    for xx in range(region.position.x,region.end.x):
                        if image.get_pixel(xx,yy).a > 0.0:
                            visible = true
                            break
                    if visible: break
                if not visible:
                    fail("Transparent-only cell %s on source %d" % [atlas,sid])
                    return
                var map_pos := Vector2i(checked,0)
                tilemap.set_cell(0,map_pos,sid,atlas,0)
                if tilemap.get_cell_source_id(0,map_pos) != sid or tilemap.get_cell_atlas_coords(0,map_pos) != atlas or tilemap.get_cell_alternative_tile(0,map_pos) != 0:
                    fail("TileMap round trip failed at %s on source %d" % [atlas,sid])
                    return
                checked += 1
        tilemap.free()
        print("PASS: %s — %d sources, %d nonempty cells, atlas regions and TileMap round trips" % [spec["name"],spec["sources"].size(),checked])
    quit(0)
