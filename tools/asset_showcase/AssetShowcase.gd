extends Control
## Standalone art review scene. It does not modify the live game's scenes.

const Terrain = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain/TerrainAutotile.gd")
const EXP := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/"
const ORIGINAL := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/"
const TERRAIN_ATLASES = [
	preload(EXP + "terrain/grass_earth.png"),
	preload(EXP + "terrain/water_sand.png"),
	preload(EXP + "terrain/grass_stone.png"),
]
const BASE_TILES = [
	preload(EXP + "terrain/earth_ground.png"),
	preload(EXP + "terrain/sand_ground.png"),
	preload(EXP + "terrain/stone_ground.png"),
]
const TREE = preload(ORIGINAL + "objects/trees/tree1.png")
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
const PLAYER_FRAMES = preload(EXP + "characters/player_action_frames.tres")
const ROWAN_FRAMES = preload(EXP + "characters/rowan_talk_frames.tres")
const BIOMES := ["Meadow", "Pond", "Ruins"]
const ACTIONS := ["idle", "move", "attack", "hit", "death"]
const DIRECTIONS := ["down", "left", "right", "up"]
const PLAYER_ACTIONS := ["cast", "hit"]

var biome_index := 0
var action_index := 0
var direction_index := 0
var player_action_index := 0
var pulse_elapsed := 0.0
var foreground := {}
var blob: AnimatedSprite2D
var player: AnimatedSprite2D
var rowan: AnimatedSprite2D
var pulse_sprites: Array[Sprite2D] = []
var biome_button: Button
var action_button: Button
var direction_button: Button
var player_button: Button


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_make_foreground()
	blob = AnimatedSprite2D.new()
	blob.name = "Blob"
	blob.sprite_frames = BLOB_FRAMES
	blob.position = Vector2(194, 151)
	blob.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(blob)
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
	_update_labels()
	_replay_all()


func _add_person(frames: SpriteFrames, pos: Vector2) -> AnimatedSprite2D:
	var person := AnimatedSprite2D.new()
	person.sprite_frames = frames
	person.position = pos
	person.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(person)
	return person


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
			if foreground.has(cell):
				var coord: Vector2i = Terrain.atlas_coords(Terrain.neighbor_mask(foreground, cell), variant)
				draw_texture_rect_region(atlas, target, Rect2(coord.x * 16, coord.y * 16, 16, 16))
	# Original tree provides an immediate scale and style comparison.
	draw_texture(TREE, Vector2(34, 69))
	draw_texture(TREE, Vector2(239, 48))
	_prop(0, Vector2(85, 129)) # rock
	_prop(1, Vector2(122, 87)) # shrub
	_prop(2, Vector2(158, 112)) # flowers
	if biome_index == 1:
		_prop(4, Vector2(178, 95)) # stump on the sand
		_prop(10, Vector2(195, 61)) # pillar on the bank
	else:
		_prop(4, Vector2(245, 119)) # stump
		_prop(10, Vector2(271, 81)) # ruin pillar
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
	draw_string(font, Vector2(6, 260), "B: biome   A: blob   P: player   D: face   Space: replay", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)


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
	_play_blob()


func _next_direction() -> void:
	direction_index = (direction_index + 1) % DIRECTIONS.size()
	_update_labels()
	_replay_all()


func _next_player_action() -> void:
	player_action_index = (player_action_index + 1) % PLAYER_ACTIONS.size()
	_update_labels()
	_play_people()


func _update_labels() -> void:
	biome_button.text = "Biome: " + BIOMES[biome_index]
	action_button.text = "Action: " + ACTIONS[action_index]
	direction_button.text = "Face: " + DIRECTIONS[direction_index]
	player_button.text = "Player: " + PLAYER_ACTIONS[player_action_index]


func _play_blob() -> void:
	var animation := StringName(ACTIONS[action_index] + "_" + DIRECTIONS[direction_index])
	blob.stop()
	blob.play(animation)


func _play_people() -> void:
	player.stop()
	rowan.stop()
	player.play(StringName(PLAYER_ACTIONS[player_action_index] + "_" + DIRECTIONS[direction_index]))
	rowan.play(StringName("talk_" + DIRECTIONS[direction_index]))


func _replay_all() -> void:
	_play_blob()
	_play_people()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_B: _next_biome()
		KEY_A: _next_action()
		KEY_D: _next_direction()
		KEY_P: _next_player_action()
		KEY_SPACE: _replay_all()
		_: return
	get_viewport().set_input_as_handled()
