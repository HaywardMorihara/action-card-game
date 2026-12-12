# RPG asset pack and 16-pixel expansion

The folders outside `expansion/` are the supplied v2.0 archive, preserved as provided. See its [README](README.md) for its CC0 notice and original author. The same original sprites also exist alongside scenes under `world/`; changing this copy will not change those scenes. The expansion is new work made for this repository. It is a starting library, not a claim that every future character, area, animation or card has been designed. No game scenes have been rewired to use it.

All expansion PNGs have transparent backgrounds where appropriate and use only the 16 colors in [the style guide](../../../../docs/art-style.md), with no antialiasing. Grid cells are 16 × 16 pixels unless stated otherwise. Coordinates and frame numbers below are zero-based, left to right. Godot's project default uses nearest-neighbor filtering. Set sprite frame regions or atlas tiles explicitly; do not scale the source image with a smoothing filter.

## Expansion sheets

| File | Layout and use |
| --- | --- |
| `ground_grass`, `ground_earth`, `ground_stone`, `ground_sand`, `ground_water`, `ground_wood`, `ground_cave` | Each is a 4 × 1 row of opaque, interchangeable 16 × 16 ground tiles. The outer pixel is uniform within each material. Use variations to reduce repetition. Water here is static. |
| `edge_grass_earth`, `edge_water_stone` | Each is a 16 × 1 row of four-way transition tiles. Frame index is a bit mask of **outer-material** neighbors: north 1, east 2, south 4, west 8. Thus 0 is the inner material and 15 has outer bands on all four sides. The first sheet puts earth around grass; the second puts stone around water. These are simple straight-edged transitions, not a complete eight-neighbor autotile set; use full outer ground for the surrounding area and hand-place or configure the masks. |
| `props` | 16 × 1 transparent sprites: rock, shrub, flowers, mushrooms, stump, barrel, crate, lantern, well, planter, ruin pillar, ruin rubble, gravestone, book stack, card pack, key. They are decorative source sprites; collision and interaction must be added in the game. |
| `enemy_seedling` | Four 16 × 16 poses: idle, compressed anticipation, raised release, recovery. Suggested starting durations: 0.3, 0.2, 0.15, 0.25 seconds. Only loop idle; play the latter poses as an attack and return to idle. There are no directional, hit or death poses yet. |
| `effect_splash`, `effect_spark` | Four-frame one-shot effects. Try 0.1 seconds per frame and hide after the final frame. |
| `effect_pollen` | Four-frame ambient loop. Try 0.2 seconds per frame. |
| `card_frames` | Four 32 × 48 frames: wood, fire, water, green. The 22 × 24 portrait window at offset (5, 6) is transparent: layer the portrait behind the frame. No text is baked in. |
| `panel_wood_9slice` | A 48 × 48 panel with 16-pixel margins, arranged as a 3 × 3 grid. Use a nine-patch with 16-pixel margins, tiling the center and edges. |

The expansion sheets can be regenerated with `python3 scripts/build_pixel_expansion.py` from the repository root (Pillow required). This script is the editable source for the expansion, including its hand-authored pixel patterns. Run it before importing in Godot. Existing v2.0 assets were not regenerated or recolored.

## What remains

The current game already has a player, a blob and boss blob, three NPC sprites, fireball, pickups, chest, playmats, buildings and seasonal/environment sheets in the original pack. The game contains additional card art and effects outside this pack. Existing sheets have different layouts and padding; consult their Godot scenes and original artwork before slicing them.

For a production-complete game, the still-open work includes complete directional and action animations for characters and enemies, additional NPCs and monsters defined by the final cast, hit/death and status effects, terrain corners and transitions for all biome combinations, larger architecture and interiors, accessible UI states, card illustrations, and bespoke landmarks and props for areas as they are designed. The candidate first expedition's garden, pollen, rain and ruins are illustrative, not final requirements. Integrate and playtest any chosen art in context, including collision, visibility, timing and mouse/touch UI; these PNGs alone do not implement those features.
