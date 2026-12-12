extends Node2D

# The same origin on both maps: the centre of the west gate.
const ROOT := "res://assets/summer/"
const SHEETS := ["tiles", "assets", "wooden_fence", "houses", "market_assets",
	"nature_assets", "cobblestone_tiles_brown", "food_merchant_spritesheet"]
const GRASS := Vector2i(1, 1)
const DIRT := Vector2i(4, 1)
const NORTH_VERGE := Vector2i(9, 10)
const SOUTH_VERGE := Vector2i(9, 8)

var sheets := {}
var ground: TileMapLayer


func install(area: Area, gate: Vector2) -> bool:
	for sheet in SHEETS:
		var path: String = ROOT + sheet + ".png"
		# A checkout may contain only .import metadata. In a Web export the
		# source PNG is intentionally absent and the loader resolves its remap.
		var available := FileAccess.file_exists(path) if OS.has_feature("editor") else ResourceLoader.exists(path)
		var texture := load(path) as Texture2D if available else null
		if not texture:
			push_warning("Summer sheets missing. See README for Mosswood art setup.")
			queue_free()
			return false
		sheets[sheet] = texture
	position = gate
	y_sort_enabled = true
	area.add_child(self)
	var hero := area.get_node("Player/Sprite2D") as Sprite2D
	hero.scale = Vector2(2, 2)
	hero.position.y = -8
	var camera := area.get_node("Player/Camera2D") as Camera2D
	camera.offset = Vector2(0, -16)
	ground = TileMapLayer.new()
	ground.z_index = -2
	ground.position.y = -8
	ground.tile_set = TileSet.new()
	ground.tile_set.tile_size = Vector2i(32, 32)
	var atlas := TileSetAtlasSource.new()
	atlas.texture = sheets.tiles
	atlas.texture_region_size = Vector2i(32, 32)
	for tile in [GRASS, DIRT, NORTH_VERGE, SOUTH_VERGE]:
		atlas.create_tile(tile)
	ground.tile_set.add_source(atlas, 0)
	add_child(ground)
	return true


func lane(first: int, end: int) -> void:
	for x in range(first, end):
		for y in range(-7, 7):
			var tile := GRASS
			match y:
				-1: tile = NORTH_VERGE
				0: tile = DIRT
				1: tile = SOUTH_VERGE
			ground.set_cell(Vector2i(x, y), 0, tile)


# Anchor regions at the feet for depth sorting, including the props above the gate.
func prop(sheet: String, region: Rect2, x: int, y: int) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = sheets[sheet]
	sprite.region_enabled = true
	sprite.region_rect = region
	sprite.position = Vector2(x, y)
	sprite.offset.y = -region.size.y / 2
	add_child(sprite)
	return sprite


func block(x: int, y: int, width: int, height: int) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 4
	body.collision_mask = 0
	body.position = Vector2(x, y)
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(width, height)
	body.add_child(shape)
	add_child(body)


func patch(x: int, y: int, variant: int = 0) -> void:
	prop("assets", Rect2(14 + variant * 53, 495, 50, 50), x, y)


func flowers(x: int, y: int, row: int) -> void:
	prop("assets", Rect2(378, 580 + 12 * row, 36, 12), x, y)


# Darker grass islands under trees and hedges, with the pack's feathered edges.
func turf(x: int, y: int, width: int) -> void:
	for i in width:
		var u := 0 if i == 0 else (64 if i == width - 1 else 32)
		prop("tiles", Rect2(u, 256, 32, 96), x + i * 32, y).z_index = -1


func gate_verges() -> void:
	# A break in the village fence and the same mushrooms on either side of the fade.
	turf(-123, -8, 5)
	turf(-86, 132, 6)
	for y in [-40, 98]:
		prop("wooden_fence", Rect2(0, 0, 96, 32), -10, y)
		block(-10, y - 6, 76, 8)
	patch(-61, -36, 1)
	patch(30, 108, 2)
	prop("assets", Rect2(411, 495, 23, 25), -41, -32)
	prop("assets", Rect2(439, 526, 26, 22), 4, 106)
	flowers(-6, -32, 2)
	flowers(-39, 108, 0)
	flowers(49, 74, 3)
