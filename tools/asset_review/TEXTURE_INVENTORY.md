# Game texture inventory

Run `python3 tools/asset_review/texture_inventory.py` in the full game checkout to list each literal PNG, WebP or JPG resource path found in `world/`, `card_game/` and `ui/`, its literal scene/script consumers, and all packed PNGs with identical dimensions and decoded RGBA pixels. `--json` provides machine-readable rows. `--check` returns a failure for a missing literal source, a missing listed alternative, or an unresolved image. The tool is read-only and requires Pillow. It skips in the standalone pack because the game directories are not included.

The inventory scans source text, including unused scenes; it does not prove a scene is reachable or that every runtime image is covered. Computed paths, embedded resources, shader output, text, fonts and procedural effects require separate review. An exact pixel match says nothing about sheet slicing, animation, collision, licensing, visual approval or integration. A listed alternative is an explicit mapping, not an assertion of pixel identity or a tested drop-in. A missing literal source is reported even when an imported Godot UID may resolve it, because the text path is the fallback if that UID is unavailable.

The current known non-identical alternatives are:

| Consumer image | Packed source and scope |
| --- | --- |
| Fourteen registered card illustrations | `expansion/cards/` has an authored 54 × 58 illustration for each ID. Selection and presentation in the game still need integration. |
| `ui/aimer.png` | `expansion/ui/aim_cursor.png` is an optional 25 × 25 alternative with hotspot `(12, 12)`, distinct from the live cursor artwork. The separate `target_reticle.png` supplies an animated 16 × 16 in-world reticle. |
| `world/areas/prototype/RuinsBarriers.png` | `expansion/terrain_supplements/ruins_barriers_tileset.tres` is a separately drawn optional TileSet preserving the first twelve atlas coordinates and collision layer. |
| `world/objects/outdoor/pumpkin.png` | The supplied pack contains the first two original 16 × 16 frames. `expansion/interactive_states/jack_o_lantern_flicker.png` supplies a separate four-frame lantern; update the scene and timing to use it. |
| `world/decoratives/christmas/snowflake.png` | `expansion/ambient/snow_particle_16.png` is a separately drawn 16 × 16 individual particle. Its centered fleck rotates differently from the original; review motion in the target scene. |

The original game snowflake is not in the supplied archive. The packed `expansion/ambient/snowfall.png` is a repeating tile overlay, not an individual particle; use the separate particle alternative when adapting that consumer.

The current game also draws lightning, thunderbolt, dark-hole and card-pickup glow procedurally. Their source behavior is not a texture reference; separately authored effects in the pack are optional and require explicit integration. The boss sheet and extra NPC sprites do not establish an active encounter or defined cast. The Christmas and autumn areas are registered legacy/demo-linked scenes; tracing New Game from the village reaches the trail and ruins rather than establishing a route to those legacy areas. Existing saves can name registered areas. These distinctions are not inferred by the automated inventory.
