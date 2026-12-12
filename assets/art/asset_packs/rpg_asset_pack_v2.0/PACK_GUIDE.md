# RPG asset pack and 16-pixel expansion

The original v2.0 archive files are preserved in their original folders. The separate `expansion/`, `original_animations/`, `source/`, `game_layouts/`, and `fonts/` folders were added in this repository. See its [README](README.md) for its CC0 notice and original author. Related sprites also exist alongside scenes under `world/`, but some have different pixel layouts despite sharing a name. Do not replace game textures by filename without checking dimensions, frames, and atlas coordinates; changing this pack copy will not change those scenes. The expansion is new work made for this repository. It is a starting library, not a claim that every future character, area, animation or card has been designed. No game scenes have been rewired to use it.

All expansion PNGs have transparent backgrounds where appropriate and use only the 16 colors in [the style guide](../../../../docs/art-style.md), with no antialiasing. Grid cells are 16 × 16 pixels unless stated otherwise. Coordinates and frame numbers below are zero-based, left to right. Godot's project default uses nearest-neighbor filtering. Set sprite frame regions or atlas tiles explicitly; do not scale the source image with a smoothing filter.

## Original archive versus current game layouts

Do not replace a game texture based on its filename alone. Three known assets used by the game differ in dimensions or frame coverage:

| Asset | Supplied archive | Current game | Pack option |
| --- | --- | --- | --- |
| Autumn grass/pathway | 944 × 16 strip | 128 × 128 atlas | Use [the reconstructed game layout](game_layouts/README.md) when the existing game TileSet is required. The historical strip is unchanged. |
| Autumn leaves | 8 × 4 | 8 × 8 | Use the [source-derived particle texture](game_layouts/README.md#falling-leaf-particle-texture), which matches the current game pixels. The original strip is preserved. |
| Pumpkin / jack-o’-lantern | 32 × 16, two frames | 48 × 16, three frames | The supplied sheet does not include the third frame used by the current jack-o’-lantern. The later frame’s redistribution terms have not been established; a separately drawn [four-frame alternative](expansion/interactive_states/README.md) requires its own animation setup. |

The original archive’s CC0 notice applies to the supplied archive. Later game files and repository source copies are separate; their terms were not established by that notice. The original archive also does not contain every image used by the current game, including the current ruins barriers and snowflake.

## Expansion sheets

| File | Layout and use |
| --- | --- |
| `ground_grass`, `ground_earth`, `ground_stone`, `ground_sand`, `ground_water`, `ground_wood`, `ground_cave` | Each is a 4 × 1 row of opaque, interchangeable 16 × 16 ground tiles. The outer pixel is uniform within each material. Use variations to reduce repetition. Water here is static. |
| `edge_grass_earth`, `edge_water_stone` | Each is a 16 × 1 row of four-way transition tiles. Frame index is a bit mask of **outer-material** neighbors: north 1, east 2, south 4, west 8. Thus 0 is the inner material and 15 has outer bands on all four sides. The first sheet puts earth around grass; the second puts stone around water. These are simple straight-edged transitions, not a complete eight-neighbor autotile set; use full outer ground for the surrounding area and hand-place or configure the masks. |
| `props` | 16 × 1 transparent sprites: rock, shrub, flowers, mushrooms, stump, barrel, crate, lantern, well, planter, ruin pillar, ruin rubble, gravestone, book stack, card pack, key. They are decorative source sprites; collision and interaction must be added in the game. |
| `enemy_seedling` | Four 16 × 16 poses: idle, compressed anticipation, raised release, recovery. Suggested starting durations: 0.3, 0.2, 0.15, 0.25 seconds. Only loop idle; play the latter poses as an attack and return to idle. The separate [complete seedling set](expansion/seedling/README.md) adds directional idle, movement, attack, hit and death resources. |
| `effect_splash`, `effect_spark` | Four-frame one-shot effects. Try 0.1 seconds per frame and hide after the final frame. |
| `effect_pollen` | Four-frame ambient loop. Try 0.2 seconds per frame. |
| `card_frames` | Four 32 × 48 frames: wood, fire, water, green. The 22 × 24 portrait window at offset (5, 6) is transparent: layer the portrait behind the frame. No text is baked in. |
| `panel_wood_9slice` | A 48 × 48 panel with 16-pixel margins, arranged as a 3 × 3 grid. Use a nine-patch with 16-pixel margins, tiling the center and edges. |

The expansion sheets can be regenerated with `python3 scripts/build_pixel_expansion.py` from the repository root (Pillow required). This script is the editable source for the expansion, including its hand-authored pixel patterns. Run it before importing in Godot. Existing v2.0 assets were not regenerated or recolored.

## Further expansion and review

[Editable original sources](source/README.md) collect matching Aseprite files from the game repository. The [game-layout autumn atlas](game_layouts/README.md) is reconstructed from the supplied CC0 strip and matches the current game’s 128 × 128 layout. The standalone showcase uses the game’s [Yoster Island font](fonts/yoster-island/README.md), with its own license.

- [Terrain](expansion/terrain/README.md): twelve eight-neighbor transition atlases, matching ground strips, mask mapping and a Godot lookup helper.
- [Grassland Ruins barriers](expansion/terrain_supplements/README.md): an optional authored, coordinate-compatible barrier atlas with matching collision, water variations and a supported-shore remap.
- [Original animations](original_animations/README.md): reusable resources and source timings for the supplied fireball, chest, draw pickup, hot chocolate and lights.
- [Character animations](expansion/characters/README.md): directional blob actions, player actions and Rowan motion, with Godot `SpriteFrames` resources.
- [Seedling animations](expansion/seedling/README.md): directional idle, movement, attack, hit and death actions, with green and optional high-contrast amber variants.
- [Boss blob animations](expansion/boss/README.md): original idle/move sheet and supplemental four-facing actions and adapter.
- [Gameplay sprites](expansion/gameplay/README.md): a cache, differentiated rewards, garden and seal states, and effects.
- [Interactive feedback](expansion/interactive_states/README.md): optional playmat, pickup and independently authored jack-o’-lantern states.
- [Pickup feedback](expansion/pickup_feedback/README.md): an optional rejection cue and light-ground lettering overlay for the supplied draw pickup.
- [Cards](expansion/cards/README.md): alternate 54 × 58 illustrations for all 14 registered card IDs and the existing 60 × 84 card template.
- [UI](expansion/ui/README.md): panel states, an optional Godot Button Theme and bounded information panel, an animated reticle and a mouse-aim cursor.
- [Ambient effects](expansion/ambient/README.md): water, grass, leaves, snowfall and firefly loops, plus an optional single snow particle.
- [Village architecture](expansion/architecture/README.md): modular roofs, walls, floors and furniture, with an assembled reference, [Godot TileSet](expansion/architecture/GODOT_TILESET.md), and [assembly and collision guidance](expansion/architecture/ASSEMBLY_AND_COLLISION.md).
- [Interior boundaries](expansion/interior_boundaries/README.md): matching side walls, south wall and a visual exit for the interior kit, with a non-colliding Godot TileSet.
- [Cave and ruin structures](expansion/structures/README.md): cliffs, stairs, entrances, walls, gates and paving, with a [Godot TileSet](expansion/structures/GODOT_TILESET.md).
- [Card action feedback](expansion/card_effects/README.md): draw, recover, banish, ingredient mix, movement, vortex and rejection cues.
- [Area feedback](expansion/area_feedback/README.md): optional, clock-driven Thunderbolt warning and Dark Hole core/pull markers sized to the current game effects.
- [Pixel strike](expansion/strike/README.md): optional tall lightning, confirmed single-target spark and separate Thunderbolt area pulse.
- [Dark Hole visual](expansion/dark_hole_visual/README.md): optional full-size core and animated decorative field, separate from the area markers.

Use the [asset review tool](../../../../tools/asset_review/README.md) to inspect sheets on different backgrounds, preview animation frames, and check palette and import metadata. The independent [Godot showcase](../../../../tools/asset_showcase/README.md) composes the terrain, props, blob and card art at the game viewport size. A separate [playable acceptance scene](../../../../tools/asset_playground/README.md) exercises representative TileMaps, test collision and animations; its interaction and physics are fixtures rather than game implementation. The [coverage inventory](../../../../docs/asset-coverage.md) maps assets to the actual game and tracks integration gaps; the [texture inventory](../../../../tools/asset_review/TEXTURE_INVENTORY.md) checks literal image references against exact or documented alternate pack assets. [Review notes](../../../../docs/asset-review-notes.md) record the critique and revisions. New work remains separate from game scenes until reviewed in context.

## What remains

The current game already has a player, a blob and boss blob, three NPC sprites, fireball, pickups, chest, playmats, buildings and seasonal/environment sheets in the original pack. The game contains additional card art and effects outside this pack. Existing sheets have different layouts and padding; consult their Godot scenes and original artwork before slicing them.

The expansion adds a directional blob set, player and NPC action and motion frames, twelve terrain-transition pairs, UI states, and illustrations for the current card list. They still need integration and playtesting. Remaining production work includes additional characters and monsters as the cast is defined, player and NPC actions beyond these sets, status effects, terrain transitions for other biome combinations, larger architecture and interiors, accessible UI behavior, and bespoke landmarks and props for areas as they are designed. The candidate first expedition's garden, pollen, rain and ruins are illustrative, not final requirements. Integrate and playtest any chosen art in context, including collision, visibility, timing and mouse/touch UI; these PNGs alone do not implement those features.
