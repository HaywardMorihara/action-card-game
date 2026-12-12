extends Node
## Used only by the generated standalone project, not by the host game.

func _init() -> void:
	# Assign after project initialization so a fresh editor import does not try
	# to load the font's import cache before that cache has been generated.
	var font: Font = load("res://assets/art/asset_packs/rpg_asset_pack_v2.0/fonts/yoster-island/yoster.ttf")
	ThemeDB.get_default_theme().default_font = font
	ThemeDB.fallback_font = font
