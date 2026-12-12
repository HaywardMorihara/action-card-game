# Godot 4.3 helper for the 47-tile terrain atlases in this folder.
# Call atlas_coords(neighbor_mask(foreground_cells, cell)); dictionary keys are
# Vector2i cells occupied by this sheet's foreground material.
extends RefCounted

const OFFSETS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1)]
const MASKS: Array[int] = [0, 1, 4, 5, 7, 16, 17, 20, 21, 23, 28, 29, 31, 64, 65, 68, 69, 71, 80, 81, 84, 85, 87, 92, 93, 95, 112, 113, 116, 117, 119, 124, 125, 127, 193, 197, 199, 209, 213, 215, 221, 223, 241, 245, 247, 253, 255]

static func neighbor_mask(foreground_cells: Dictionary, cell: Vector2i) -> int:
    var mask: int = 0
    for i in range(8):
        if foreground_cells.has(cell + OFFSETS[i]):
            mask |= 1 << i
    return mask

static func normalize(mask: int) -> int:
    mask &= 255
    for item in [[2, 1, 4], [8, 4, 16], [32, 16, 64], [128, 64, 1]]:
        if (mask & item[1]) == 0 or (mask & item[2]) == 0:
            mask &= ~item[0]
    return mask

static func atlas_coords(raw_mask: int, variant: int = 0) -> Vector2i:
    var index: int = MASKS.find(normalize(raw_mask))
    assert(index >= 0)
    return Vector2i(index % 8, index / 8 + clampi(variant, 0, 3) * 6)
