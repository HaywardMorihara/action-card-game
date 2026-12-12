extends SceneTree

const FONT_PATH := "res://assets/art/asset_packs/rpg_asset_pack_v2.0/fonts/yoster-island/yoster.ttf"

func _initialize() -> void:
	call_deferred("check_font")

func check_font() -> void:
	if not ProjectSettings.has_setting("autoload/PackFont"):
		print("SKIP: standalone font check requires the generated pack project")
		quit(0)
		return
	var font := load(FONT_PATH) as Font
	if font == null or ThemeDB.get_default_theme().default_font != font or ThemeDB.fallback_font != font:
		push_error("Standalone default and fallback fonts must both use bundled Yoster")
		quit(1)
		return
	print("PASS: standalone default and fallback fonts use the bundled Yoster font")
	quit(0)
