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
