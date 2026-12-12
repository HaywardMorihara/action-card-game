# Asset coverage and integration inventory

This inventory maps the artwork in the current checkout to the game that actually consumes it. It is a snapshot, not evidence that every image has passed visual review or that the final game's content has been specified. The [style guide](art-style.md) describes the desired 16-pixel visual direction; the [pack guide](../assets/art/asset_packs/rpg_asset_pack_v2.0/PACK_GUIDE.md) describes the separate reusable source sheets. Existing game scenes generally use files under `world/` and `card_game/`, not the copies in the pack. A source sheet existing in the pack does not by itself make it active in the game.

## Registered cards

[CardDictionary.gd](../card_game/cards/CardDictionary.gd) is the authoritative list of the 14 currently registered IDs. Each row below has a scene that points to the listed 54 × 58 artwork. The scene, not the image filename, supplies the card's effect and description. Presence means an image is assigned; it is not a style or gameplay approval. The current card base is [Card.tscn](../card_game/card/Card.tscn), which uses [card.png](../card_game/card/card.png) (two 60 × 84 frames) and displays the illustration separately. A 32 × 48 expansion card frame is therefore not a drop-in replacement for this base.

| ID | Card scene | Assigned art |
| --- | --- | --- |
| `fireball` | [FireballCard.tscn](../card_game/cards/fireball/FireballCard.tscn) | [fireball_card.png](../card_game/cards/fireball/fireball_card.png) |
| `lightning_bolt` | [LightningBoltCard.tscn](../card_game/cards/lightning_bolt/LightningBoltCard.tscn) | [lightning_bolt_card.png](../card_game/cards/lightning_bolt/lightning_bolt_card.png) |
| `banish` | [banish.tscn](../card_game/cards/prototype/banish.tscn) | [banish.png](../card_game/cards/prototype/banish.png) |
| `berzerker` | [berzerker.tscn](../card_game/cards/prototype/berzerker.tscn) | [berzerker.png](../card_game/cards/prototype/berzerker.png) |
| `dark_hole` | [dark_hole.tscn](../card_game/cards/prototype/dark_hole.tscn) | [dark_hole.png](../card_game/cards/prototype/dark_hole.png) |
| `fast_feet` | [fast_feet.tscn](../card_game/cards/prototype/fast_feet.tscn) | [fast_feet.png](../card_game/cards/prototype/fast_feet.png) |
| `injection` | [injection.tscn](../card_game/cards/prototype/injection.tscn) | [injection.png](../card_game/cards/prototype/injection.png) |
| `potion` | [potion.tscn](../card_game/cards/prototype/potion.tscn) | [potion.png](../card_game/cards/prototype/potion.png) |
| `quick_bandage` | [quick_bandage.tscn](../card_game/cards/prototype/quick_bandage.tscn) | [quick_bandage.png](../card_game/cards/prototype/quick_bandage.png) |
| `regroup` | [regroup.tscn](../card_game/cards/prototype/regroup.tscn) | [regroup.png](../card_game/cards/prototype/regroup.png) |
| `thunderbolt` | [thunderbolt.tscn](../card_game/cards/prototype/thunderbolt.tscn) | [thunderbolt.png](../card_game/cards/prototype/thunderbolt.png) |
| `mandrake_root` | [mandrake_root.tscn](../card_game/cards/prototype/mandrake_root.tscn) | [mandrake_root.png](../card_game/cards/prototype/mandrake_root.png) |
| `dragons_blood` | [dragons_blood.tscn](../card_game/cards/prototype/dragons_blood.tscn) | [dragons_blood.png](../card_game/cards/prototype/dragons_blood.png) |
| `belladonna` | [belladonna.tscn](../card_game/cards/prototype/belladonna.tscn) | [belladonna.png](../card_game/cards/prototype/belladonna.png) |

Alternate 54 × 58 illustrations for all 14 IDs are now available in the [pack](../assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/cards/README.md), but are not yet assigned to these scenes. The prototype illustrations use a repeated icon and ring treatment and include colors outside Endesga 16, including pink and purple. The existing fireball illustration uses Endesga 16; the lightning illustration uses additional colors. Reconcile those visuals with the art direction in an actual hand and deck editor; do not infer approval merely from a populated image path. The source design asks for mystery on the face, while the current base has a description control. Its behavior should be reviewed in context rather than removed solely on the basis of this inventory.

## Characters and world feedback

The pack also contains [alternate player, Rowan and blob action frames](../assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/characters/README.md). These source assets and their Godot animation resources are separate from the active scenes listed below.

| Asset and consumer | Available now | Integration or review gap |
| --- | --- | --- |
| [Player.tscn](../world/player/Player.tscn) and [player sheet](../world/player/player-spritesheet.png) | 41 horizontal 18 × 18 cells; idle and walk in four directions and a death sequence are registered in the scene. The original character design targets a 16 × 16 figure; do not slice the existing padded sheet on a 16-pixel stride. | Review casting and damage feedback, pose readability and animation alignment in play. New action poses need explicit scene and timing integration. |
| [BlobMonster.tscn](../world/entities/monsters/blob/BlobMonster.tscn) and [blob sheet](../world/entities/monsters/blob/blob-1.png) | 19 horizontal 16 × 16 cells; the scene registers left/right idle and movement, using horizontal flipping. | [Monster.gd](../world/entities/monsters/Monster.gd) currently pursues and damages on collision, frees immediately on defeat, and has a death-animation TODO. A separate attack anticipation, hit response and death sequence are not registered; animation alone cannot establish an attack state the game does not yet have. |
| [Rowan in StartingArea](../world/areas/starting_area/StartingArea.tscn), [TownResident.tscn](../world/entities/npcs/TownResident.tscn) | [npc-1.png](../world/entities/npcs/npc-1.png) is a single 16 × 16 sprite; [npc-2.png](../world/entities/npcs/npc-2.png) and [npc-3.png](../world/entities/npcs/npc-3.png) are also single sprites. | Rowan is static. Additional views or animation require both art and scene behavior; the other two sprites are not proof of a defined cast. |
| [Boss blob sheet](../world/entities/monsters/bosses/boss-blob.png) | Existing 1520 × 80 sheet. | The pack also has a [boss animation resource and supplemental actions](../assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/boss/README.md). There is no active boss scene or designed encounter; timings are provisional. |
| [Fireball.tscn](../world/attacks/Fireball.tscn) and [fireball.png](../world/attacks/fireball.png) | Nine 16 × 16 cells; four flying frames and five explosion frames are registered. | Check launch, impact and lifetime at gameplay speed. |
| [LightningStrike.gd](../world/attacks/LightningStrike.gd), [PrototypeThunderbolt.gd](../world/attacks/PrototypeThunderbolt.gd), [DarkHole.gd](../world/attacks/DarkHole.gd) | Current effects are drawn procedurally in code. | Their smooth lines, alpha and colors are not limited to the Endesga 16 sprite palette. A pixel-art replacement needs behavior and visual timing checks; simply adding an effect sheet does not replace these draws. |
| [DrawPickup.tscn](../world/pickups/DrawPickup.tscn), [draw_pickup.png](../world/pickups/draw_pickup.png) | Three 16 × 16 cells, with an idle loop. | Readability of drawing a card versus permanently finding one needs testing during play. [PrototypeCardPickup.tscn](../world/pickups/PrototypeCardPickup.tscn) uses the assigned card's art and a procedural glow. [heal_pickup.png](../world/pickups/heal_pickup.png) and [new_card_pickup.png](../world/pickups/new_card_pickup.png) exist as source sheets; do not assume they are wired to equivalent pickup scenes. |
| [TreasureChest.tscn](../world/interactives/TreasureChest.tscn), [treasure_chest.png](../world/interactives/treasure_chest.png) | Opening and closing use three horizontal 17 × 17 cells. | Preserve its frame geometry and test closed/open state when changing it. |
| [Playmat.tscn](../world/interactives/Playmat.tscn), [playmats.png](../world/interactives/playmats.png) | Existing preparation/save interactive and sprite sheet. | Verify visual distinction from decoration and legibility at gameplay zoom. |

## Areas and terrain

The supplied autumn strip is 944 × 16, while the game uses a 128 × 128 layout; [a source-derived game-layout atlas](../assets/art/asset_packs/rpg_asset_pack_v2.0/game_layouts/README.md) now matches it. The supplied autumn leaves are 8 × 4 while the game leaves are 8 × 8. Treat these as distinct layouts, not interchangeable same-name files.

The pack provides [eight-neighbor 47-mask terrain atlases](../assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain/README.md) for twelve material pairs. They are not assigned to the existing area scenes.

[AreaRegistry.gd](../world/areas/GlobalAreaRegistry.gd) lists the area IDs. The current New Game route includes [Mosswood Village](../world/areas/starting_area/StartingArea.tscn), [Mosswood Trail](../world/areas/first_level/FirstLevel.tscn), and [Grassland Ruins](../world/areas/prototype/PrototypeArea.tscn). These scenes use [OutdoorGrassAndPathwayTileSet.tres](../world/areas/tiles/OutdoorGrassAndPathwayTileSet.tres); the ruins also use [RuinsBarriers.tres](../world/areas/prototype/RuinsBarriers.tres). The pack has a separately authored [coordinate-compatible barrier alternative](../assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/terrain_supplements/README.md), not currently assigned to the game. Existing houses, trees, signs, fences, bench and lamp are separate scenes under `world/`. The registered [demo](../world/areas/demo/DemoArea.tscn), [autumn](../world/areas/autumn/AutumnArea.tscn), and [Christmas](../world/areas/christmas/ChristmasArea.tscn) scenes have their own existing seasonal combinations. [InteriorTileSet.tres](../world/areas/tiles/InteriorTileSet.tres) supplies existing interior tiles.

For the new pack, verify terrain transitions in assembled maps, including outside edges, inside corners, islands and narrow paths. Check transparent sprites over both light and dark ground, collision footprints, object sorting and walkable boundaries. Import metadata and a clean export establish technical compatibility, not that a map is visually complete or that an asset is used by the game. The active [Mosswood milestone](milestones/1-mosswood-village-and-trail.md) separately specifies licensed 32 × 32 art for its review; resolve that art-direction choice when integrating a different set.

## Acceptance and future scope

For any claimed finished set, establish a named, finite content list and record its status. Verify every referenced file, dimensions and frame bounds, transparent padding, palette, nearest-neighbor import, frame order and timing; review animation in motion and terrain in actual combinations. Exercise the affected assets through normal game flow with mouse and touch at gameplay zoom, including saves when persistence is involved. Record the human visual review and any deviations from the art guide.

The [game design](game-design.md) deliberately leaves the broader cast, future card catalogue, regions and story open. The [candidate expedition](milestones/2-first-expedition.md) explicitly calls its rain, pollen, garden and cache sequence an illustrative pitch. Those concepts are useful design opportunities, not a finite checklist of confirmed assets. A production-complete claim for the entire future game needs that scope and visual acceptance to be established as the game is designed.
