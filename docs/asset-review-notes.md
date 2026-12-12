# Asset pack review notes

Review of the 16-pixel expansion, December 12, 2026. These notes describe an independent review and the resulting revisions; they are not a substitute for a creator's visual approval or gameplay playtest.

| Finding | Revision |
| --- | --- |
| Four-way terrain edges were rectangular, lacked inner corners, and ground looked like random speckles. | Added twelve 47-mask eight-neighbor atlases, four variants per mask, matching ground strips, Godot TileSets and a lookup helper. Replaced dense noise and repeating edge nicks with sparse material-specific marks and varied tufts. The builder checks 4,096 local join patterns. |
| Blob attack poses clipped their cell and directions were hard to distinguish; the hit was unclear. | Reworked directional lunge displacement and trailing cues within the 16 × 16 cells; added a body-color hit flash. The reviewer rechecked clipping and motion cues. |
| Player cast hands looked detached and the hit looked like a wobble. | Connected the sleeves and hands, added an opposite-arm up gesture, planted the feet, and made recoil and flash more visible. The reviewer rechecked all directions for clipping. |
| Chest looked like a growing box, and draw/new-card pickups were too similar. | Added a raised hinged lid and visible cavity, a larger separated draw arrow, and a distinct permanent-card symbol. Contextual labels are still needed to explain the rewards. |
| Card illustrations repeated backgrounds and several silhouettes were ambiguous. | Varied the settings, revised banish, bandage, potion, regroup, vortex and fireball, and added a few native-pixel accents. A second review found the identified silhouette problems improved; fine-detail scale remains an artistic choice to review in context. |
| A yellow/white reticle could disappear on snow or sand. | Added adjacent cool and warm values; isolated composites remain legible on tested light and dark palette colors. |
| Cave entrances and stairs in the first structure sample did not meet the lower and upper ground. | Extended the stairs to the full face and aligned the threshold. The reviewer rechecked the composed route against the 16px player. |
| Interior walls and floors were hard to distinguish, and repeated roof and floor marks emphasized the grid. | Added a baseboard and wall-mounted shelf, shortened windows, and reduced repeated marks. The reviewer rechecked the player-scale example. |
| Early weather loops jumped across tile edges or lost contrast on bright surfaces. | Added 16-frame one-pixel periodic motion for leaves and snow and paired light/dark snow and firefly pixels. Pixel checks cover wrapping; tiled neighbors must share a phase. |
| Rowan’s first walking poses looked static. | Widened alternating soles and added a small passing-frame bob; a second review found the stride clearer without clipping. |
| The first marsh looked like ordinary grass and water, and the red blob disappeared against red lava. | Added subdued marsh water and reeds; changed lava to orange with red crust. Review composites show the player and blob visible, although real encounter contrast still needs testing. |
| The boss attack poses touched the frame edges and varied in volume. | Added margins and tapered silhouettes, balanced the poses, and rechecked the resulting animation. |

The [Godot showcase](../tools/asset_showcase/README.md) and [sheet inspector](../tools/asset_review/README.md) make these assets reviewable. The [coverage inventory](asset-coverage.md) distinguishes source sheets from images currently used by game scenes. Remaining checks include integration with actual animations and effects, gameplay timing and contrast, accessible UI behavior, collision/navigation, mouse/touch input, and visual acceptance. The broader game design leaves future cast and area content open.

## Checks after the review

A clean standalone Godot 4.3 project loaded the showcase, all 12 terrain TileSets, both modular TileSets, the character and boss SpriteFrames, and the four effect/ambient/UI SpriteFrames sets. Mechanical checks covered 47 terrain masks across four variants, modular joins and atlas regions, animation frame bounds and timing, palette and alpha, and weather wraparound. The 17 grid-alignment warnings from the sheet inspector are the intentionally 54 × 58 card art/template and padded 18 × 18 player frames.

In an isolated temporary game copy, all 14 existing card art files were replaced with the corresponding pack illustrations. From New Game, the tester walked to the home playmat and opened the deck editor. Fireball and Lightning Bolt were visible in the starting hand, trunk, and deck at the expected size; mouse hover and an emulated touch tap raised a card and displayed its description. No browser console or page errors were observed. The other 12 cards were not in that default collection, and touch dragging, casting, and a physical device were not tested. The temporary substitutions were not applied to the live game.

The independent Web showcase was also tested with a mouse across its six views and the boss toggle, facing, actions, and replay. This establishes that the review interface works; it does not establish gameplay collision, visual hierarchy in every level, or creator approval. See [asset coverage](asset-coverage.md) for the remaining integration work and open content scope.
