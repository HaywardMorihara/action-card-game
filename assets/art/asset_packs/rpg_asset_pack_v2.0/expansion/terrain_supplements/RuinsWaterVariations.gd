# Optional Godot 4.3 helper: add sparse, stable ripple cells to a TileMapLayer
# that already uses ruins_barriers_tileset.tres. It touches no positions,
# source IDs, alternatives, or shoreline cells and never touches the scene file.
extends RefCounted
const TEXTURE := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/ruins_barriers.png"

static func apply_water(layer: TileMapLayer, salt: int = 0) -> int:
    if layer == null or layer.tile_set == null or not layer.tile_set.has_source(0):
        push_error("Expected a TileMapLayer with the ruins barrier source 0")
        return -1
    var atlas := layer.tile_set.get_source(0) as TileSetAtlasSource
    if atlas == null or atlas.texture == null or atlas.texture.resource_path != TEXTURE:
        push_error("The layer does not use the authored ruins barrier texture")
        return -1
    var changed := 0
    for cell in layer.get_used_cells():
        if layer.get_cell_source_id(cell) != 0 or layer.get_cell_atlas_coords(cell) != Vector2i.ZERO or layer.get_cell_alternative_tile(cell) != 0:
            continue
        # Three of twelve buckets contain different ripple marks; the other
        # nine remain quiet water. Vector3i hash includes negative positions.
        var bucket: int = posmod(hash(Vector3i(cell.x, cell.y, salt)), 12)
        if bucket < 3:
            layer.set_cell(cell, 0, Vector2i(17 + bucket, 0), 0)
            changed += 1
    return changed

# Optional visual repair for simple one- or two-sided outside banks. Uses a
# snapshot of occupied water cells, so order of TileMapLayer iteration cannot
# affect results. Unsupported opposite/three/four-sided islands are reported
# and left unchanged. Concave corners also need the full 47-mask terrain
# atlas; they are reported rather than silently receiving an incomplete edge.
static func apply_shores(layer: TileMapLayer) -> Dictionary:
    if layer == null or layer.tile_set == null or not layer.tile_set.has_source(0):
        push_error("Expected a TileMapLayer with the ruins barrier source 0")
        return {"changed": -1, "unsupported": 0}
    var atlas := layer.tile_set.get_source(0) as TileSetAtlasSource
    if atlas == null or atlas.texture == null or atlas.texture.resource_path != TEXTURE:
        push_error("The layer does not use the authored ruins barrier texture")
        return {"changed": -1, "unsupported": 0}
    var water_cells := {}
    for cell in layer.get_used_cells():
        var coords := layer.get_cell_atlas_coords(cell)
        if layer.get_cell_source_id(cell) == 0 and layer.get_cell_alternative_tile(cell) == 0 and coords.y == 0 and coords.x in [0, 1, 2, 3, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23]:
            water_cells[cell] = coords.x
    # Mask bits denote exterior directions: N=1, E=2, S=4, W=8.
    var shore_tiles := {1: 1, 2: 12, 4: 2, 8: 3, 9: 13, 3: 14, 12: 15, 6: 16}
    var shore_variants := {1: 20, 2: 21, 4: 22, 8: 23}
    var directions := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
    var changed := 0
    var unsupported := 0
    var corner_pairs := [[Vector2i.UP, Vector2i.RIGHT], [Vector2i.RIGHT, Vector2i.DOWN], [Vector2i.DOWN, Vector2i.LEFT], [Vector2i.LEFT, Vector2i.UP]]
    for cell in water_cells:
        # No cell in this strip depicts an inner corner. Do not silently lose
        # a diagonal notch where both adjacent side cells remain water.
        var has_inner_corner := false
        for pair in corner_pairs:
            if water_cells.has(cell + pair[0]) and water_cells.has(cell + pair[1]) and not water_cells.has(cell + pair[0] + pair[1]):
                has_inner_corner = true
                break
        if has_inner_corner:
            unsupported += 1
            continue
        var mask := 0
        for i in range(4):
            if not water_cells.has(cell + directions[i]):
                mask |= 1 << i
        if mask == 0:
            continue
        if not shore_tiles.has(mask):
            unsupported += 1
            continue
        var desired: int = shore_tiles[mask]
        # Position-stable alternate marks make long shorelines less regular;
        # alternatives have the same material on every cell edge.
        if shore_variants.has(mask) and posmod(hash(cell), 2) == 1:
            desired = shore_variants[mask]
        if water_cells[cell] != desired:
            layer.set_cell(cell, 0, Vector2i(desired, 0), 0)
            changed += 1
    return {"changed": changed, "unsupported": unsupported}
