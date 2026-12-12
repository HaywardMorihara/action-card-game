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
