extends Control
## 480x270 review fixture, not the live game or its coordinate bindings.
const BASE := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/"
const PANEL: PackedScene = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/ui/BoundedInfoPanel.tscn")
const BUTTON_THEME: Theme = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/ui/ButtonTheme.tres")
const FONT: Font = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/fonts/yoster-island/yoster.ttf")
const GROUND: Texture2D = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain/earth_ground.png")
const PLAYER: Texture2D = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/player/player-spritesheet.png")
const BLOB: Texture2D = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/entities/monsters/blob/blob-1.png")
const CARD_BASE: Texture2D = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/cards/card_template_60x84.png")
const FIRE: Texture2D = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/cards/fireball.png")
const LIGHTNING: Texture2D = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/cards/lightning_bolt.png")
const SPEED: Texture2D = preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/cards/fast_feet.png")

var info: Control
var switcher: Button
var show_aim := false
var safe := Rect2(4,4,472,262)
var reserved: Array[Rect2] = [Rect2(4,4,245,42),Rect2(360,4,116,30),Rect2(0,225,480,45),Rect2(220,145,100,24),Rect2(225,88,90,40)]

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_label("Grassland Ruins   Health 3", Rect2(8,7,250,18))
	_add_label("Blobs left 30", Rect2(8,25,160,18))
	_add_label("Draw", Rect2(245,146,65,18))
	switcher = Button.new()
	switcher.theme = BUTTON_THEME
	switcher.position = Vector2(366,6)
	switcher.size = Vector2(108,26)
	switcher.text = "Show Hint"
	switcher.pressed.connect(_toggle_mode)
	add_child(switcher)
	info = PANEL.instantiate()
	add_child(info)
	call_deferred("_update_info")

func _add_label(text: String, rect: Rect2) -> void:
	var label := Label.new()
	label.position = rect.position
	label.size = rect.size
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_shadow_color", Color("3f2832"))
	label.add_theme_constant_override("shadow_offset_x",1)
	label.add_theme_constant_override("shadow_offset_y",1)
	add_child(label)

func _draw() -> void:
	# A sparse terrain and hand composition using the pack's real art at 1x.
	for y in range(17):
		for x in range(30):
			draw_texture_rect_region(GROUND, Rect2(x*16,y*16,16,16), Rect2(((x+y)%4)*16,0,16,16))
	draw_texture_rect_region(PLAYER,Rect2(236,95,18,18),Rect2(0,0,18,18))
	draw_texture_rect_region(BLOB,Rect2(287,99,16,16),Rect2(15*16,0,16,16))
	var arts := [FIRE,LIGHTNING,SPEED,LIGHTNING,FIRE]
	for i in range(5):
		var x := 89 + i*60
		var y := 207 if i != 2 else 195
		draw_texture_rect_region(CARD_BASE,Rect2(x,y,60,84),Rect2(60,0,60,84))
		draw_texture_rect(arts[i],Rect2(x+3,y+2,54,58),false)

func _toggle_mode() -> void:
	show_aim = not show_aim
	switcher.text = "Show Card" if show_aim else "Show Hint"
	_update_info()

func _update_info() -> void:
	var anchor := Rect2(287,99,16,16) if show_aim else Rect2(209,195,60,45)
	var message := "Tap a target" if show_aim else "Move 25% faster for 30 seconds."
	var accepted: bool = info.present(message, anchor, safe, reserved)
	if not accepted:
		push_warning("No safe information-panel position in preview")

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_toggle_mode()
