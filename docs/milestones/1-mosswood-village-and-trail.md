# 1. Polish Mosswood Village and Mosswood Trail

**Status: Active**

Build the opening route with Schwarnhild’s matching 32×32 environment packs. From New Game, a player should recognize the village, find the western trail, and play a card deliberately in the first fight.

## Art direction

Use the standard edition of [Summer Village](https://schwarnhild.itch.io/summer-village) for buildings, cobblestones, stalls, and village props. Use the standard edition of [Summer Plains](https://schwarnhild.itch.io/summer-plains-tileset-and-asset-pack-32x32-pixels) for paths, trees, rocks, and trail landmarks. Both editions are available at a price of the downloader’s choosing. Compose the maps from the artist’s actual tiles and sprites. If a pack is missing from the workspace, obtain its standard edition from the linked page or ask Nathaniel to supply the download.

Credit Schwarnhild and link both packs in the game credits. For the public GitHub repository, track the tile layout, import instructions, and Godot configuration while keeping the redistributable source of the game separate from the licensed art. Keep pack archives and raw sheets out of public commits. Use the original art directly in Godot and observe the usage terms on each pack page.

## First visual review

Build a short playable sample from the village’s western approach through the trail entrance. Frame a village landmark the player can navigate by, then use the same path material to lead into a visibly wilder stretch. Keep the player, Rowan, and hand HUD in view where they appear in play. Check the 32×32 art against character height, doorways, collision, and camera zoom at the actual game resolution.

Show Nathaniel a playable Web preview and matching before-and-after screenshots at gameplay zoom, one from each side of the transition. Include a view with the hand open so he can judge how the cards sit against the scenery. Get his visual sign-off on this sample before extending the treatment to the full route. Use his feedback on scale, composition, and readability to guide the remaining map and UI work.

## Full-route playtest

| Part of the playtest | What success looks like |
| --- | --- |
| Find the trail | The player can orient themselves in the village and find the western exit. Rowan can give directions. Paths, sightlines, and landmarks make those directions meaningful on screen. |
| Explore the trail | The village and trail have distinct identities. A recognizable feature draws the player forward. Scenery makes walkable space and boundaries legible, and the first encounter has room to see and evade an attack. Choose tiles, props, and animations where the route needs them. |
| Use the hand | On mouse and touch, the player can read a card, aim it, cancel an aim, and commit a play. The hand, targeting feedback, and HUD leave the relevant action visible. |
| Read the fight | The player can anticipate a blob attack, react, and tell a hit from a miss. Animation, effects, and sound make the timing and outcome clear. After clearing the trail the player can find the way back to the village. |

## Acceptance playtest

Start a fresh Web game. Ask a player to explore the village and try the trail. Let them choose their route and cards without coaching. Observe where they hesitate, what they aim at, and whether they recognize the result. Check aiming and canceling on both mouse and touch. Ask which moment felt best and where they fought the controls or lost their bearings.

Bring Nathaniel the playable build, the observed rough spots, and any remaining gaps against the table. The milestone closes when the route works end to end and Nathaniel judges the presentation and feel good enough to carry forward.
