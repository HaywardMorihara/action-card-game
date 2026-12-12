extends Node2D
## Standalone acceptance scene; all level behavior here is test-only.

const EXP := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/"
const Terrain = preload(EXP + "terrain/TerrainAutotile.gd")
const GROUNDS = [
	preload(EXP + "terrain/grass_earth_tileset.tres"),
	preload(EXP + "terrain/cave_stone_tileset.tres"),
	preload(EXP + "terrain/grass_stone_tileset.tres"),
]
const ARCHITECTURE = preload(EXP + "architecture/ArchitectureTileSet.tres")
const STRUCTURES = preload(EXP + "structures/StructuresTileSet.tres")
const PLAYER_SHEET = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/player/player-spritesheet.png")
const PLAYER_ACTIONS = preload(EXP + "characters/player_action_frames.tres")
const BLOB_FRAMES = preload(EXP + "characters/blob_sprite_frames.tres")
const PLAYER_SHADOW = preload(EXP + "characters/player_action_shadow.png")
const BLOB_SHADOW = preload(EXP + "characters/blob_action_shadow.png")
const GAMEPLAY_FRAMES = preload(EXP + "gameplay/sprite_frames.tres")
const ROOMS := ["Village", "Cave", "Ruins"]
const DIRECTIONS := ["down", "left", "right", "up"]
const IDLE := [0, 22, 26, 18]
const WALK := [[15, 16, 17, 14], [7, 8, 9, 6], [11, 12, 13, 10], [19, 20, 21, 18]]
const SPEED := 100.0
const FALLBACK_KEYS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"move_up": [KEY_W, KEY_UP],
	"move_down": [KEY_S, KEY_DOWN],
}

var room_index := 0
var facing := 0
var show_collision := false
var touch_direction := Vector2.ZERO
var held_directions := {}
var walk_elapsed := 0.0
var blob_cooldown := 1.0
var cache_open := false
var is_casting := false
var collision_rects: Array[Rect2] = []
var floor_layer: TileMapLayer
var building_layer: TileMapLayer
var overlay_layer: TileMapLayer
var obstacles: Node2D
var actors: Node2D
var player: CharacterBody2D
var player_sprite: Sprite2D
var player_action: AnimatedSprite2D
var player_shadow: Sprite2D
var blob: AnimatedSprite2D
var telegraph: AnimatedSprite2D
var effect: AnimatedSprite2D
var cache: AnimatedSprite2D
var reward: AnimatedSprite2D
var room_label: Label
var status_label: Label
var left_exit_label: Label
var right_exit_label: Label
var debug_overlay: Node2D
var room_epoch := 0
var created_input_actions: Array[StringName] = []


func _ready() -> void:
	_ensure_movement_actions()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	floor_layer = _layer(GROUNDS[0])
	building_layer = _layer(ARCHITECTURE)
	overlay_layer = _layer(STRUCTURES)
	obstacles = Node2D.new()
	obstacles.name = "Obstacles"
	add_child(obstacles)
	actors = Node2D.new()
	actors.y_sort_enabled = true
	add_child(actors)
	_make_player()
	var blob_shadow := Sprite2D.new()
	blob_shadow.texture = BLOB_SHADOW
	blob_shadow.position = Vector2(317, 135)
	blob_shadow.modulate = Color(0, 0, 0, 0.5)
	actors.add_child(blob_shadow)
	blob = _animated(BLOB_FRAMES, Vector2(317, 135))
	blob.name = "Blob"
	# Keep the warning cue beside the blob and above actor sprites so it stays
	# legible on the red silhouette and is not hidden by a nearby player.
	telegraph = _animated(GAMEPLAY_FRAMES, Vector2(335, 135))
	telegraph.z_index = 10
	telegraph.name = "Telegraph"
	telegraph.visible = false
	effect = _animated(GAMEPLAY_FRAMES, Vector2.ZERO)
	effect.name = "Effect"
	effect.visible = false
	effect.animation_finished.connect(func(): effect.visible = false)
	cache = _animated(GAMEPLAY_FRAMES, Vector2(235, 170))
	cache.name = "Cache"
	cache.animation_finished.connect(_cache_finished)
	reward = _animated(GAMEPLAY_FRAMES, Vector2(255, 170))
	reward.name = "Reward"
	reward.visible = false
	debug_overlay = Node2D.new()
	debug_overlay.set_script(preload("res://tools/asset_playground/DebugOverlay.gd"))
	debug_overlay.world = self
	debug_overlay.z_index = 100
	add_child(debug_overlay)
	_make_hud()
	_set_room(0, Vector2(45, 150))


func _ensure_movement_actions() -> void:
	# The game has its own mappings; a standalone exported pack may not.
	# Never replace or augment an action that already exists in the host project.
	for action_name: String in FALLBACK_KEYS:
		if InputMap.has_action(action_name):
			continue
		InputMap.add_action(action_name, 0.5)
		created_input_actions.append(StringName(action_name))
		for keycode: int in FALLBACK_KEYS[action_name]:
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			InputMap.action_add_event(action_name, event)


func _exit_tree() -> void:
	for action_name: StringName in created_input_actions:
		if InputMap.has_action(action_name):
			InputMap.erase_action(action_name)
	created_input_actions.clear()


func _layer(tiles: TileSet) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.tile_set = tiles
	add_child(layer)
	return layer


func _animated(frames: SpriteFrames, pos: Vector2) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.position = pos
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	actors.add_child(sprite)
	return sprite


func _make_player() -> void:
	player = CharacterBody2D.new()
	player.name = "Player"
	player.collision_layer = 2
	player.collision_mask = 1
	actors.add_child(player)
	var body := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 5
	capsule.height = 10
	body.shape = capsule
	body.position = Vector2(0, 4)
	player.add_child(body)
	player_sprite = Sprite2D.new()
	player_sprite.texture = PLAYER_SHEET
	player_sprite.hframes = 41
	player_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	player.add_child(player_sprite)
	player_shadow = Sprite2D.new()
	player_shadow.texture = PLAYER_SHADOW
	player_shadow.modulate = Color(0, 0, 0, 0.5)
	player_shadow.visible = false
	player.add_child(player_shadow)
	player_action = AnimatedSprite2D.new()
	player_action.sprite_frames = PLAYER_ACTIONS
	player_action.visible = false
	player_action.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	player.add_child(player_action)
	player_action.animation_finished.connect(_cast_finished)


func _set_room(next: int, spawn: Vector2) -> void:
	room_index = clampi(next, 0, 2)
	room_epoch += 1
	player.position = spawn
	floor_layer.tile_set = GROUNDS[room_index]
	floor_layer.clear()
	building_layer.clear()
	building_layer.tile_set = ARCHITECTURE if room_index == 0 else STRUCTURES
	overlay_layer.clear()
	for child in obstacles.get_children():
		child.free()
	collision_rects.clear()
	_fill_floor()
	_add_bounds()
	match room_index:
		0: _make_village()
		1: _make_cave()
		2: _make_ruins()
	_add_obstacle(Rect2(228, 170, 14, 7)) # cache foot
	cache_open = false
	cache.play("cache_closed")
	reward.visible = false
	blob.position = Vector2(317, 135)
	blob.play("idle_down")
	blob_cooldown = 1.0
	telegraph.visible = false
	effect.visible = false
	room_label.text = ROOMS[room_index]
	left_exit_label.text = ROOMS[room_index - 1] if room_index > 0 else ""
	right_exit_label.text = ROOMS[room_index + 1] if room_index < 2 else ""
	status_label.text = "Walk to edges • Interact near cache • Cast near blob"
	queue_redraw()


func _fill_floor() -> void:
	var cells := {}
	for y in range(2, 14):
		for x in range(30):
			# Irregular island exercises inner and outer 47-mask corners.
			var dx := float(x - 15) / 13.0
			var dy := float(y - 8) / 5.7
			if dx * dx + dy * dy < 1.0 and not (x in [5, 6] and y in [5, 6]):
				cells[Vector2i(x, y)] = true
	for y in range(2, 14):
		for x in range(30):
			var cell := Vector2i(x, y)
			var variant := posmod(x * 3 + y, 4)
			if cells.has(cell):
				floor_layer.set_cell(cell, 0, Terrain.atlas_coords(Terrain.neighbor_mask(cells, cell), variant))
			else:
				floor_layer.set_cell(cell, 1, Vector2i(variant, 0))


func _add_bounds() -> void:
	_add_obstacle(Rect2(0, 28, 480, 5))
	_add_obstacle(Rect2(0, 215, 480, 5))
	# Side openings line up with the 104–176px exit corridor.
	for x in [0, 475]:
		_add_obstacle(Rect2(x, 32, 5, 72))
		_add_obstacle(Rect2(x, 176, 5, 44))
	if room_index == 0:
		_add_obstacle(Rect2(0, 104, 5, 72))
	if room_index == 2:
		_add_obstacle(Rect2(475, 104, 5, 72))


func _add_obstacle(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position + rect.size / 2.0
	body.collision_layer = 1
	body.collision_mask = 0
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	shape_node.shape = shape
	body.add_child(shape_node)
	obstacles.add_child(body)
	collision_rects.append(rect)


func _make_village() -> void:
	# Seven-cell building from the actual architecture TileSet. The visible door is closed.
	for y in range(5):
		for x in range(7):
			var edge := 0 if x == 0 else (2 if x == 6 else 1)
			var source_x := y * 3 + edge if y < 3 else edge
			var source_y := 0 if y < 3 else y - 2
			if y >= 3 and x == 3:
				source_x = 4
			elif y >= 3 and x in [1, 5]:
				source_x = 3
			building_layer.set_cell(Vector2i(4 + x, 3 + y), 0, Vector2i(source_x, source_y))
	_add_obstacle(Rect2(64, 48, 112, 48))
	# No interior is implemented here: the closed door and facade both block.
	_add_obstacle(Rect2(64, 96, 112, 32))


func _face(source_id: int) -> void:
	for y in range(3):
		for x in range(11):
			var column := 0 if x == 0 else (2 if x == 10 else 1)
			building_layer.set_cell(Vector2i(4 + x, 3 + y), source_id, Vector2i(column, y))


func _fixed_structure(source_id: int, origin: Vector2i) -> void:
	var atlas := STRUCTURES.get_source(source_id) as TileSetAtlasSource
	for y in range(3):
		for x in range(3):
			if atlas.has_tile(Vector2i(x, y)):
				overlay_layer.set_cell(origin + Vector2i(x, y), source_id, Vector2i(x, y))


func _make_cave() -> void:
	building_layer.tile_set = STRUCTURES
	_face(3)
	_fixed_structure(10, Vector2i(9, 3))
	# Entrance starts at x=144; the painted threshold spans local x=[13,36).
	_add_obstacle(Rect2(64, 48, 93, 48))
	_add_obstacle(Rect2(180, 48, 60, 48))
	_add_obstacle(Rect2(157, 48, 23, 18))


func _make_ruins() -> void:
	building_layer.tile_set = STRUCTURES
	_face(6)
	_fixed_structure(9, Vector2i(8, 3))
	_fixed_structure(11, Vector2i(15, 4))
	_add_obstacle(Rect2(64, 48, 64, 48))
	_add_obstacle(Rect2(176, 48, 64, 48))
	# Gate origin is (240,64); its documented feet are local (4,43) and (32,43).
	_add_obstacle(Rect2(244, 107, 12, 4))
	_add_obstacle(Rect2(272, 107, 12, 4))


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if not touch_direction.is_zero_approx():
		input = touch_direction.normalized()
	if input.length() > 0.1:
		if absf(input.x) > absf(input.y):
			facing = 2 if input.x > 0 else 1
		else:
			facing = 0 if input.y > 0 else 3
	player.velocity = input * SPEED
	player.move_and_slide()
	if not is_casting:
		walk_elapsed += delta
		player_sprite.frame = IDLE[facing] if input.is_zero_approx() else WALK[facing][int(walk_elapsed / 0.12) % 4]
	_check_exit()
	_update_blob(delta)
	if show_collision:
		debug_overlay.queue_redraw()


func _check_exit() -> void:
	if player.position.y < 104 or player.position.y > 176:
		return
	if player.position.x > 469 and room_index < 2:
		_set_room(room_index + 1, Vector2(16, player.position.y))
	elif player.position.x < 11 and room_index > 0:
		_set_room(room_index - 1, Vector2(464, player.position.y))


func _update_blob(delta: float) -> void:
	blob_cooldown -= delta
	if blob_cooldown <= 0.0:
		if player.position.distance_to(blob.position) < 58:
			telegraph.visible = true
			telegraph.play("attack_telegraph")
			blob.play("attack_down")
			status_label.text = "Blob attack: warning ring"
			blob_cooldown = 2.4
			get_tree().create_timer(0.8).timeout.connect(_end_blob_attack.bind(room_epoch), CONNECT_ONE_SHOT)
		else:
			blob_cooldown = 0.2


func _end_blob_attack(epoch: int) -> void:
	if epoch == room_epoch and is_instance_valid(blob):
		telegraph.visible = false
		blob.play("idle_down")
		if status_label.text == "Blob attack: warning ring":
			status_label.text = "Attack complete"


func _interact() -> void:
	if player.position.distance_to(cache.position) > 32:
		status_label.text = "Move closer to the cache to interact"
		return
	if cache_open:
		status_label.text = "Cache already open (sample resets on transition)"
		return
	cache_open = true
	cache.play("cache_opening")
	status_label.text = "Opening cache: new-card reward"


func _cache_finished() -> void:
	if cache_open and cache.animation == &"cache_opening":
		cache.play("cache_open")
		reward.visible = true
		reward.play("reward_new_card")


func _cast() -> void:
	if is_casting:
		return
	is_casting = true
	player_sprite.visible = false
	player_shadow.visible = true
	player_action.visible = true
	player_action.play(StringName("cast_" + DIRECTIONS[facing]))
	if player.position.distance_to(blob.position) < 64:
		blob.play("hit_down")
		effect.position = blob.position
		effect.visible = true
		effect.play("hit_impact")
		blob_cooldown = 1.5
		get_tree().create_timer(0.45).timeout.connect(_end_blob_attack.bind(room_epoch), CONNECT_ONE_SHOT)
		status_label.text = "Cast hit: impact and blob reaction"
	else:
		effect.position = player.position + Vector2(0, -12)
		effect.visible = true
		effect.play("water_cast")
		status_label.text = "Cast preview • approach blob to test hit"


func _cast_finished() -> void:
	is_casting = false
	player_action.visible = false
	player_shadow.visible = false
	player_sprite.visible = true



func _make_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var hud := Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(hud)
	var top := ColorRect.new()
	top.color = Color(0.08, 0.12, 0.14, 0.94)
	top.position = Vector2.ZERO
	top.size = Vector2(480, 30)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(top)
	var bottom := ColorRect.new()
	bottom.color = Color(0.08, 0.12, 0.14, 0.94)
	bottom.position = Vector2(0, 220)
	bottom.size = Vector2(480, 50)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(bottom)
	room_label = _label(hud, Rect2(5, 2, 90, 24), 12)
	status_label = _label(hud, Rect2(96, 4, 305, 20), 8)
	left_exit_label = _label(hud, Rect2(5, 105, 75, 16), 8)
	right_exit_label = _label(hud, Rect2(402, 105, 74, 16), 8)
	right_exit_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_button(hud, "Boxes", Rect2(405, 2, 72, 26), _toggle_collision)
	_direction_button(hud, "L", Rect2(4, 239, 35, 27), Vector2.LEFT)
	_direction_button(hud, "U", Rect2(41, 222, 35, 23), Vector2.UP)
	_direction_button(hud, "D", Rect2(41, 246, 35, 23), Vector2.DOWN)
	_direction_button(hud, "R", Rect2(78, 239, 35, 27), Vector2.RIGHT)
	_label(hud, Rect2(124, 228, 190, 34), 9).text = "WASD or arrows to move\nE: interact   Space: cast"
	_button(hud, "Interact", Rect2(322, 228, 72, 32), _interact)
	_button(hud, "Cast", Rect2(398, 228, 76, 32), _cast)


func _label(parent: Control, bounds: Rect2, font_size: int) -> Label:
	var label := Label.new()
	label.position = bounds.position
	label.size = bounds.size
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_shadow_color", Color.BLACK)
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _button(parent: Control, text: String, bounds: Rect2, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.position = bounds.position
	button.size = bounds.size
	button.add_theme_font_size_override("font_size", 9)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button


func _direction_button(parent: Control, text: String, bounds: Rect2, direction: Vector2) -> void:
	var button := Button.new()
	button.text = text
	button.position = bounds.position
	button.size = bounds.size
	button.add_theme_font_size_override("font_size", 12)
	button.button_down.connect(_direction_changed.bind(direction, true))
	button.button_up.connect(_direction_changed.bind(direction, false))
	parent.add_child(button)


func _direction_changed(direction: Vector2, pressed: bool) -> void:
	if pressed:
		held_directions[direction] = true
	else:
		held_directions.erase(direction)
	touch_direction = Vector2.ZERO
	for held: Vector2 in held_directions:
		touch_direction += held


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		held_directions.clear()
		touch_direction = Vector2.ZERO


func _toggle_collision() -> void:
	show_collision = not show_collision
	debug_overlay.visible = show_collision
	debug_overlay.queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_E: _interact()
		KEY_SPACE: _cast()
		KEY_F: _toggle_collision()
		_: return
	get_viewport().set_input_as_handled()
