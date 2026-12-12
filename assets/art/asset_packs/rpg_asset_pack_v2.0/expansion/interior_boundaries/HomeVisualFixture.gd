extends RefCounted
const ARCH = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/architecture/ArchitectureTileSet.tres")
const BOUNDARY = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/interior_boundaries/InteriorBoundariesTileSet.tres")
static func put(layer: TileMapLayer, cell: Vector2i, index: int) -> void:
    layer.set_cell(cell, 0, Vector2i(index % 8, index / 8))
static func apply(area: Node2D) -> void:
    # Retain the real Home floor and the original invisible collision layer.
    var walls := area.get_node("Walls") as TileMapLayer
    walls.visible = false
    var back := TileMapLayer.new()
    back.tile_set = ARCH
    back.z_index = -1
    area.add_child(back)
    var boundary := TileMapLayer.new()
    boundary.tile_set = BOUNDARY
    boundary.z_index = -1
    area.add_child(boundary)
    for x in range(-7,7):
        var col := 0 if x == -7 else (2 if x == 6 else 1)
        back.set_cell(Vector2i(x,-11),1,Vector2i(col,0))
        put(boundary,Vector2i(x,-10),1 if x == -7 else (4 if x == 6 else 14))
        back.set_cell(Vector2i(x,-9),1,Vector2i(col,2))
    for y in range(-8,0):
        put(boundary,Vector2i(-7,y),0 if y == -8 else 1)
        put(boundary,Vector2i(6,y),3 if y == -8 else 4)
    for x in range(-7,7):
        put(boundary,Vector2i(x,0),2 if x == -7 else (5 if x == 6 else (7 if x == -1 else (8 if x == 0 else 6))))
        put(boundary,Vector2i(x,1),12 if x == -7 else (13 if x == 6 else (10 if x == -1 else (11 if x == 0 else 9))))
