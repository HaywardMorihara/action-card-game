extends Control
## Standalone art review scene. It does not modify the live game's scenes.

const Terrain = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain/TerrainAutotile.gd")
const EXP := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/"
const ORIGINAL := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/"
const TERRAIN_ATLASES = [
	preload(EXP + "terrain/grass_earth.png"),
	preload(EXP + "terrain/water_sand.png"),
	preload(EXP + "terrain/grass_stone.png"),
	preload(EXP + "terrain/grass_earth.png"),
	preload(EXP + "terrain/grass_earth.png"),
	preload(EXP + "terrain/cave_stone.png"),
]
const BASE_TILES = [
	preload(EXP + "terrain/earth_ground.png"),
	preload(EXP + "terrain/sand_ground.png"),
	preload(EXP + "terrain/stone_ground.png"),
	preload(EXP + "terrain/earth_ground.png"),
	preload(EXP + "terrain/earth_ground.png"),
	preload(EXP + "terrain/stone_ground.png"),
]
const TREE = preload(ORIGINAL + "objects/trees/tree1.png")
const EXTERIOR = preload(EXP + "architecture/exterior.png")
const INTERIOR = preload(EXP + "architecture/interior.png")
const FURNITURE = preload(EXP + "architecture/furniture.png")
const CLIFF = preload(EXP + "structures/cliff_cave.png")
const CAVE_ENTRANCE = preload(EXP + "structures/cave_entrance.png")
const RUIN_WALL = preload(EXP + "structures/ruin_wall.png")
const RUIN_STAIRS = preload(EXP + "structures/ruin_stairs.png")
const RUIN_GATE = preload(EXP + "structures/ruin_gate.png")
const PROPS = preload(EXP + "props.png")
const CACHE = preload(EXP + "gameplay/cache_open.png")
const REWARD = preload(EXP + "gameplay/reward_new_card.png")
const DRAW_REWARD = preload(EXP + "gameplay/reward_draw.png")
const RETICLE = preload(EXP + "ui/target_reticle.png")
const CARDS = preload(EXP + "cards/card_template_60x84.png")
const CARD_ART = [
	preload(EXP + "cards/fireball.png"),
	preload(EXP + "cards/lightning_bolt.png"),
	preload(EXP + "cards/potion.png"),
]
const BLOB_FRAMES = preload(EXP + "characters/blob_sprite_frames.tres")
const SEEDLING_FRAMES = preload(EXP + "seedling/seedling_frames.tres")
const BOSS_FRAMES = preload(EXP + "boss/boss_directional_frames.tres")
const BOSS_ADAPTER = preload(EXP + "boss/boss_facing.gd")
const BLOB_SHADOW = preload(EXP + "characters/blob_action_shadow.png")
const SEEDLING_SHADOW = preload(EXP + "seedling/seedling_shadow.png")
const BOSS_SHADOW = preload(EXP + "boss/boss_shadow.png")
const PLAYER_FRAMES = preload(EXP + "characters/player_action_frames.tres")
const ROWAN_FRAMES = preload(EXP + "characters/rowan_talk_frames.tres")
const BIOMES := ["Meadow", "Pond", "Ruins", "Village", "Interior", "Cave"]
const ACTIONS := ["idle", "move", "attack", "hit", "death"]
const DIRECTIONS := ["down", "left", "right", "up"]
const PLAYER_ACTIONS := ["cast", "hit"]
const ENEMIES := ["blob", "seedling", "boss"]
const DIRECTION_VECTORS := [Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2.UP]

var biome_index := 0
var action_index := 0
var direction_index := 0
var player_action_index := 0
var enemy_index := 0
var pulse_elapsed := 0.0
var foreground := {}
var blob: AnimatedSprite2D
var blob_shadow: Sprite2D
var seedling: AnimatedSprite2D
var seedling_shadow: Sprite2D
var boss: AnimatedSprite2D
var boss_shadow: Sprite2D
var player: AnimatedSprite2D
var rowan: AnimatedSprite2D
var pulse_sprites: Array[Sprite2D] = []
var biome_button: Button
var action_button: Button
var direction_button: Button
var player_button: Button
var enemy_button: Button


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_make_foreground()
	blob_shadow = _add_shadow(BLOB_SHADOW, Vector2(194, 151), Color(0, 0, 0, 0.5))
	blob = _add_person(BLOB_FRAMES, Vector2(194, 151))
	blob.name = "Blob"
	blob.frame_changed.connect(_sync_enemy_shadows)
	seedling_shadow = _add_shadow(SEEDLING_SHADOW, Vector2(194, 151), Color(0, 0, 0, 0.5))
	seedling = _add_person(SEEDLING_FRAMES, Vector2(194, 151))
	seedling.name = "Seedling"
	seedling.visible = false
	seedling.frame_changed.connect(_sync_enemy_shadows)
	boss_shadow = _add_shadow(BOSS_SHADOW, Vector2(240, 151), Color(1, 1, 1, 0.55))
	boss = BOSS_ADAPTER.new()
	boss.name = "Boss"
	boss.sprite_frames = BOSS_FRAMES
	boss.position = Vector2(240, 151)
	boss.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	boss.visible = false
	add_child(boss)
	boss.frame_changed.connect(_sync_enemy_shadows)
	player = _add_person(PLAYER_FRAMES, Vector2(144, 143))
	rowan = _add_person(ROWAN_FRAMES, Vector2(222, 101))
	_add_pulse(RETICLE, Vector2(225, 143))
	_add_pulse(DRAW_REWARD, Vector2(124, 190))
	_add_pulse(REWARD, Vector2(184, 190))
	biome_button = _add_button(Rect2(4, 3, 103, 21), _next_biome)
	action_button = _add_button(Rect2(110, 3, 103, 21), _next_action)
	direction_button = _add_button(Rect2(216, 3, 105, 21), _next_direction)
	var replay_button := _add_button(Rect2(324, 3, 70, 21), _replay_all)
	replay_button.text = "Replay"
	player_button = _add_button(Rect2(397, 3, 79, 21), _next_player_action)
	enemy_button = _add_button(Rect2(397, 247, 79, 20), _toggle_enemy)
	_update_labels()
	_replay_all()


func _add_person(frames: SpriteFrames, pos: Vector2) -> AnimatedSprite2D:
	var person := AnimatedSprite2D.new()
	person.sprite_frames = frames
	person.position = pos
	person.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(person)
	return person


func _add_shadow(texture: Texture2D, pos: Vector2, tint: Color) -> Sprite2D:
	var shadow := Sprite2D.new()
	shadow.texture = texture
	shadow.position = pos
	shadow.modulate = tint
	shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shadow.visible = false
	add_child(shadow)
	return shadow


func _add_pulse(texture: Texture2D, pos: Vector2) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.hframes = 4
	sprite.position = pos
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	pulse_sprites.append(sprite)


func _process(delta: float) -> void:
	pulse_elapsed += delta
	if pulse_elapsed >= 0.16:
		pulse_elapsed = fmod(pulse_elapsed, 0.16)
		for sprite in pulse_sprites:
			sprite.frame = (sprite.frame + 1) % 4


func _add_button(bounds: Rect2, callback: Callable) -> Button:
	var button := Button.new()
	button.position = bounds.position
	button.size = bounds.size
	button.add_theme_font_size_override("font_size", 9)
	button.pressed.connect(callback)
	add_child(button)
	return button


func _make_foreground() -> void:
	foreground.clear()
	# A deliberately irregular island exposes outer corners and inner inlets.
	for y in range(2, 17):
		for x in range(30):
			var dx: float
			var dy: float
			if biome_index == 1:
				dx = float(x - 20) / 6.0
				dy = float(y - 9) / 4.0
			else:
				dx = float(x - 14) / 12.0
				dy = float(y - 9) / 6.0
			if dx * dx + dy * dy < 1.0 and not (biome_index != 1 and x in [7, 8] and y in [6, 7]):
				foreground[Vector2i(x, y)] = true


func _draw() -> void:
	var atlas: Texture2D = TERRAIN_ATLASES[biome_index]
	var base: Texture2D = BASE_TILES[biome_index]
	for y in range(17):
		for x in range(30):
			var cell := Vector2i(x, y)
			var variant := posmod(x * 3 + y * 5, 4)
			var target := Rect2(x * 16, y * 16, 16, 16)
			draw_texture_rect_region(base, target, Rect2(variant * 16, 0, 16, 16))
			if biome_index == 4:
				draw_texture_rect_region(INTERIOR, target, Rect2((variant % 2) * 16, 16, 16, 16))
			elif foreground.has(cell):
				var coord: Vector2i = Terrain.atlas_coords(Terrain.neighbor_mask(foreground, cell), variant)
				draw_texture_rect_region(atlas, target, Rect2(coord.x * 16, coord.y * 16, 16, 16))
	match biome_index:
		2: _draw_ruins()
		3: _draw_village()
		4: _draw_interior()
		5: _draw_cave()
		_:
			# Original tree provides an immediate scale and style comparison.
			draw_texture(TREE, Vector2(34, 69))
			draw_texture(TREE, Vector2(239, 48))
			_prop(0, Vector2(85, 129)) # rock
			_prop(1, Vector2(122, 87)) # shrub
			_prop(2, Vector2(158, 112)) # flowers
			if biome_index == 1:
				_prop(4, Vector2(178, 95))
				_prop(10, Vector2(195, 61))
			else:
				_prop(4, Vector2(245, 119))
				_prop(10, Vector2(271, 81))
	draw_texture_rect_region(CACHE, Rect2(81, 173, 16, 16), Rect2(0, 0, 16, 16))
	# Labels make the character and pickup samples identifiable during review.
	draw_rect(Rect2(126, 121, 38, 11), Color(0.12, 0.16, 0.18, 0.88))
	draw_rect(Rect2(205, 80, 36, 11), Color(0.12, 0.16, 0.18, 0.88))
	draw_string(ThemeDB.fallback_font, Vector2(129, 129), "Player", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(208, 88), "Rowan", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	# The captions distinguish a temporary draw from a permanent collection reward.
	draw_rect(Rect2(106, 200, 44, 12), Color(0.12, 0.16, 0.18, 0.88))
	draw_rect(Rect2(158, 200, 57, 12), Color(0.12, 0.16, 0.18, 0.88))
	draw_string(ThemeDB.fallback_font, Vector2(111, 209), "Draw", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(162, 209), "New card", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	# Card fronts and illustrations are layered at their native dimensions.
	for i in range(CARD_ART.size()):
		var pos := Vector2(288 + i * 61, 160)
		draw_texture_rect_region(CARDS, Rect2(pos, Vector2(60, 84)), Rect2(60, 0, 60, 84))
		draw_texture(CARD_ART[i], pos + Vector2(3, 3))
	draw_rect(Rect2(0, 0, 480, 27), Color(0.12, 0.16, 0.18, 0.92))
	draw_rect(Rect2(0, 246, 480, 24), Color(0.12, 0.16, 0.18, 0.92))
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(6, 260), "B: view  A: action  P: player  D: face  E: enemy  Space: replay", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)


func _tile(texture: Texture2D, column: int, row: int, pos: Vector2) -> void:
	draw_texture_rect_region(texture, Rect2(pos, Vector2(16, 16)), Rect2(column * 16, row * 16, 16, 16))


func _draw_village() -> void:
	# Assemble a seven-cell-wide building from exterior atlas pieces.
	var origin := Vector2(32, 42)
	for y in range(5):
		for x in range(7):
			var edge := 0 if x == 0 else (2 if x == 6 else 1)
			var source_x: int
			var source_y: int
			if y < 3:
				source_x = y * 3 + edge
				source_y = 0
			else:
				source_x = edge
				source_y = y - 2
				if x == 3:
					source_x = 4 # door top and threshold
				elif x in [1, 5]:
					source_x = 3 # paired window cells
			_tile(EXTERIOR, source_x, source_y, origin + Vector2(x * 16, y * 16))
	draw_texture(TREE, Vector2(239, 48))
	_prop(1, Vector2(171, 111))


func _draw_interior() -> void:
	# Back wall, desk and furniture are drawn as real atlas cells on wood floor.
	var origin := Vector2(32, 42)
	for x in range(15):
		var edge := 0 if x == 0 else (2 if x == 14 else 1)
		var source_x := 3 if x in [4, 10] else edge
		_tile(INTERIOR, source_x, 0, origin + Vector2(x * 16, 0))
		_tile(INTERIOR, source_x, 2, origin + Vector2(x * 16, 16))
	for y in range(2):
		for x in range(2):
			_tile(FURNITURE, x, y, Vector2(46 + x * 16, 80 + y * 16))
	for x in range(2):
		_tile(FURNITURE, 2 + x, 0, Vector2(100 + x * 16, 95))
	_tile(FURNITURE, 4, 0, Vector2(137, 101))
	_tile(FURNITURE, 5, 0, Vector2(242, 95))
	_tile(FURNITURE, 5, 1, Vector2(242, 111))
	_tile(FURNITURE, 6, 0, Vector2(181, 107))


func _face(texture: Texture2D, origin: Vector2, width: int) -> void:
	for y in range(3):
		for x in range(width):
			var column := 0 if x == 0 else (2 if x == width - 1 else 1)
			_tile(texture, column, y, origin + Vector2(x * 16, y * 16))


func _draw_ruins() -> void:
	_face(RUIN_WALL, Vector2(32, 48), 9)
	draw_texture(RUIN_STAIRS, Vector2(80, 48))
	draw_texture(RUIN_GATE, Vector2(205, 58))
	_prop(10, Vector2(48, 126))
	_prop(11, Vector2(245, 129))


func _draw_cave() -> void:
	_face(CLIFF, Vector2(32, 48), 10)
	draw_texture(CAVE_ENTRANCE, Vector2(96, 48))
	_prop(0, Vector2(61, 128))
	_prop(0, Vector2(240, 125))


func _prop(frame: int, pos: Vector2) -> void:
	draw_texture_rect_region(PROPS, Rect2(pos, Vector2(16, 16)), Rect2(frame * 16, 0, 16, 16))


func _next_biome() -> void:
	biome_index = (biome_index + 1) % BIOMES.size()
	_make_foreground()
	_update_labels()
	queue_redraw()


func _next_action() -> void:
	action_index = (action_index + 1) % ACTIONS.size()
	_update_labels()
	_play_enemy()


func _next_direction() -> void:
	direction_index = (direction_index + 1) % DIRECTIONS.size()
	_update_labels()
	_replay_all()


func _toggle_enemy() -> void:
	enemy_index = (enemy_index + 1) % ENEMIES.size()
	_update_labels()
	_play_enemy()


func _next_player_action() -> void:
	player_action_index = (player_action_index + 1) % PLAYER_ACTIONS.size()
	_update_labels()
	_play_people()


func _update_labels() -> void:
	biome_button.text = "Biome: " + BIOMES[biome_index]
	action_button.text = "Action: " + ACTIONS[action_index]
	direction_button.text = "Face: " + DIRECTIONS[direction_index]
	player_button.text = "Player: " + PLAYER_ACTIONS[player_action_index]
	enemy_button.text = "Enemy: " + ENEMIES[enemy_index]


func _play_enemy() -> void:
	blob.stop()
	seedling.stop()
	boss.stop()
	blob.visible = enemy_index == 0
	seedling.visible = enemy_index == 1
	boss.visible = enemy_index == 2
	var action: String = ACTIONS[action_index]
	var animation := StringName(action + "_" + DIRECTIONS[direction_index])
	match enemy_index:
		0: blob.play(animation)
		1: seedling.play(animation)
		2: boss.call("play_facing", action, DIRECTION_VECTORS[direction_index])
	_sync_enemy_shadows()


func _show_small_shadow(sprite: AnimatedSprite2D) -> bool:
	var name := sprite.animation
	return not (name.begins_with("death_") and sprite.frame >= sprite.sprite_frames.get_frame_count(name) - 1)


func _sync_enemy_shadows() -> void:
	# One-shot deaths end in a transparent cell: hide the shadow as that cell begins.
	if is_instance_valid(blob_shadow) and is_instance_valid(blob):
		blob_shadow.visible = enemy_index == 0 and _show_small_shadow(blob)
	if is_instance_valid(seedling_shadow) and is_instance_valid(seedling):
		seedling_shadow.visible = enemy_index == 1 and _show_small_shadow(seedling)
	if is_instance_valid(boss_shadow) and is_instance_valid(boss):
		boss_shadow.visible = enemy_index == 2 and bool(boss.call("requires_external_shadow"))


func _play_people() -> void:
	player.stop()
	rowan.stop()
	player.play(StringName(PLAYER_ACTIONS[player_action_index] + "_" + DIRECTIONS[direction_index]))
	rowan.play(StringName("talk_" + DIRECTIONS[direction_index]))


func _replay_all() -> void:
	_play_enemy()
	_play_people()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_B: _next_biome()
		KEY_A: _next_action()
		KEY_D: _next_direction()
		KEY_P: _next_player_action()
		KEY_E: _toggle_enemy()
		KEY_SPACE: _replay_all()
		_: return
	get_viewport().set_input_as_handled()
