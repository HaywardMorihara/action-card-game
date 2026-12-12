# Action Card Game

Action Card Game is a top-down pixel-art adventure made in Godot 4.3. Move in real time, drag cards out of your hand to cast spells or change your draw pile, and discover new cards as you explore. New Game starts in Mosswood Village, where Rowan can point you west to Mosswood Trail or east to Grassland Ruins, an area adapted from the [2023 prototype](https://github.com/HaywardMorihara/2023-action-card-game-prototype).

## Directory structure

| Path | Contents |
| --- | --- |
| `project.godot`, `Main.tscn`, `Main.gd` | Godot configuration and the gameplay scene that connects the world, card system, and UI. |
| `card_game/` | Card scenes, art, effect scripts, live deck and hand logic, discard pile, and deck editor. |
| `world/` | Area scenes and tiles, player and monsters, attacks, pickups, props, and interactives. |
| `ui/` | Menus, touch joystick, targeting, transitions, theme, and fonts. |
| `data/`, `default_save_data.tres` | Save resource types and New Game defaults. |
| `assets/` | Shared artwork. Individual cards and world objects also keep assets next to their scenes. |
| `scripts/`, `script_templates/` | Tile-map maintenance utilities and Godot script templates. |

## Architecture

- The main menu starts or loads a game through `GlobalState`. `Main` loads the active area using `GlobalAreaRegistry`, hosts `CardGame` on a canvas layer, and coordinates transitions, pausing, and touch input.
- `CardDictionary` maps stable card IDs to scenes. Each scene supplies its art, description, and a `CardEffect` script. `CardGame` resolves plays and owns the live draw pile, hand, and discard pile. Effects use the active area for actions such as aiming and firing.
- An `Area` hosts the player, monsters, and pickups. `GlobalSignals` carries world events such as area transitions, while `GlobalCardGame` carries card and hand events.
- `GlobalState` saves the equipped deck, trunk, last playmat, and discovered rewards as Godot resources in `user://save_data.tres`. Temporary changes to the live draw pile and hand belong to the current run.

## Run locally

Install **Godot 4.3 Standard**. To see the Mosswood route, install the Summer sheets below before importing the project. Open `project.godot` in the editor and press **F5**. To launch it from a terminal, run these commands in the repository root.

```sh
godot --headless --path . --editor --import
godot --path .
```

On desktop, move with **WASD** or the arrow keys. On touch devices, use the on-screen joystick. Approach and face Rowan, then press **E** or click or tap **Talk**. Drag a card out of the hand to play it, then click or tap a target if prompted. Playmats provide access to saving and deck editing.

### Mosswood art setup

Mosswood uses Schwarnhild’s standard 32×32 packs. Download [Summer Village](https://schwarnhild.itch.io/summer-village) and [Summer Plains](https://schwarnhild.itch.io/summer-plains-tileset-and-asset-pack-32x32-pixels). Keep both ZIPs outside the checkout. From the project root, use Python 3 to copy the eight required PNGs unchanged, then import them with Godot 4.3.

```sh
python3 scripts/import_summer.py ~/Downloads/summer_village_v1.0.zip ~/Downloads/summer_plains_v1.0_standard.zip
godot --headless --path . --editor --import
```

The licenses allow use in games and prohibit redistribution of the assets. See each pack page and its included license. Keep the archives, sheets, and exported game data out of Git. Only the Godot `.import` settings belong in `assets/summer/` under version control.

[SummerRoad](world/areas/mosswood/SummerRoad.gd) builds the shared lane from the original atlas, using the gap in the fence as the origin. [StartingArea](world/areas/starting_area/StartingArea.gd) and [MosswoodTrail](world/areas/first_level/MosswoodTrail.gd) place the market, woodland, river crossing and campsite around that lane. Without all eight imported sheets, the game logs a warning and retains its original scenery. Check for the red market stall west of Rowan in **New Game** before exporting a visual review build.

## Export and deploy the Web build

Install the matching **4.3.stable export templates** from Godot’s **Editor → Manage Export Templates**. The checked-in **Web** preset uses the Compatibility renderer and single-threaded export.

From the repository root, export to a directory outside the checkout and serve it over HTTP.

```sh
BUILD_DIR="$(mktemp -d)"
godot --headless --path . --editor --import
godot --headless --path . --export-release Web "$BUILD_DIR/index.html"
python3 -m http.server 8787 --bind 127.0.0.1 --directory "$BUILD_DIR"
```

Open [http://127.0.0.1:8787/](http://127.0.0.1:8787/) and check **New Game**, movement, and an aimed card. Check touch input in a mobile browser or Chromium’s device emulation when relevant. Stop the local server with **Ctrl+C** and continue in the same shell.

The current deployment is an authenticated **Codex Cloud HTTP preview**. In the current workspace, the server listens on port **3000** and serves `/workspace/action-card-preview/web`. Export from the commit you’re deploying. Copy the entire verified export to a fresh directory named for that commit so the HTML, JavaScript, WebAssembly, and game data stay together.

```sh
PREVIEW_ROOT=/workspace/action-card-preview/web
PREVIEW_ROUTE="first-level/$(git rev-parse --short HEAD)"
mkdir -p "$PREVIEW_ROOT/$PREVIEW_ROUTE"
cp -R "$BUILD_DIR/." "$PREVIEW_ROOT/$PREVIEW_ROUTE/"
curl --fail --head "http://127.0.0.1:3000/$PREVIEW_ROUTE/index.wasm"
```

In a new Cloud workspace, configure an HTTP preview for port 3000, set `PREVIEW_ROOT` to a directory outside the checkout, and serve it with `python3 -m http.server 3000 --bind 0.0.0.0 --directory "$PREVIEW_ROOT"`. Verify the game at the deployed route and share the Cloud preview URL with `/$PREVIEW_ROUTE/` appended. The preview stays available while the Cloud environment and server are running.

## Project documentation

Read the [game design brief](docs/game-design.md) for the player experience, prototype lessons, and open design questions.

Follow the [development loop](loop.md) for the active [milestone](docs/milestones/).

See [AGENTS.md](AGENTS.md) for contributor instructions and [TODO.md](TODO.md) for the backlog.
