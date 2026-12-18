# FLINCH

A two-player, side-view 2D fighting game built around cancelling. Each Fighter has 6 Health, a walk and jump, and three Actions: Dash, Attack and Parry. Any Action can be Cancelled at any point while it runs, at the cost of Cancel Meter which recharges slowly over time. The game is about baiting the opponent into committing, and reading when they will Cancel.

**Play it in your browser:** <https://www.santibenfer.com/flinch/>

Both players share one keyboard. The main menu shows which build you're running in the bottom-right corner ("Build <commit> · <date>"). If it's older than the latest push, refresh the page.

## Controls

| | Player 1 | Player 2 |
|---|---|---|
| Walk | A / D | ← / → |
| Jump | W | ↑ |
| Crouch / Cancel | S | ↓ |
| Attack | F | , |
| Parry | G | . |
| Dash | H | / |

- **Cancel:** pressing Crouch during an Attack or Dash cancels it and uses one point of Cancel Meter. Holding it otherwise crouches.
- **Esc** goes back to the main menu during a match.
- Menus work with the mouse, or with the arrow keys and Enter.

The Godot build doesn't support gamepads yet.

## Running it from source

1. Install **Godot 4.8**, the standard build (not .NET). Get it from [godotengine.org](https://godotengine.org/download) or Steam.
2. Clone the repo:

   ```bash
   git clone https://github.com/ActuallySanta/flinch.git
   ```

3. Open Godot, choose **Import**, and select `Flinch/project.godot`. The Godot project lives in the `Flinch/` folder, not the repo root.
4. Press **F5** (Run Project). The game starts on the main menu (`Scenes/UI/main_menu.tscn`).

To jump straight into a fight, open `Scenes/GamePlay.tscn` and press **F6** (Run Current Scene).

## Web build and deploys

Every push to `main` builds the game for the web and publishes it to GitHub Pages, using [`.github/workflows/deploy-web.yml`](.github/workflows/deploy-web.yml). You can also start a deploy by hand from the **Actions** tab (**Deploy web build** → **Run workflow**), and pick another branch there.

The workflow:

1. Downloads Godot and its export templates (cached between runs). The version is set by `GODOT_VERSION` at the top of the workflow. Change it when the project moves to a new Godot version.
2. Imports the project headless and exports it with the **Web** preset in [`Flinch/export_presets.cfg`](Flinch/export_presets.cfg).
3. Writes the commit and date to `Flinch/build_info.txt`, which the main menu shows.
4. Uploads the export and deploys it to Pages.

`Visuals/Models/Samurai.blend` is removed before the import, because importing a `.blend` needs Blender and the build runner doesn't have it. No scene uses it; the Samurai scenes use `Samurai.fbx`.

To export a web build on your own machine, install the 4.8 export templates (**Editor → Manage Export Templates**), then use **Project → Export → Web**. It writes to `build/web/` at the repo root, which git ignores. Browsers won't run the export from a `file://` path, so serve the folder, for example with `python -m http.server` inside `build/web`.

## Docs and prototype

- [`CONTEXT.md`](CONTEXT.md): the glossary of game terms (Fighter, Action, Cancel, Commitment, Bout, Separation and so on).
- [`prototype/index.html`](prototype/index.html): a playable HTML/canvas prototype. Open it in a browser and play local versus, or set P2 to a bot. It has a tuning bench for frame data and meter values.

The prototype's fixed-60 fps `step()` simulation is kept separate from its drawing code, so it can be ported to `_physics_process`.

### Prototype controls

| | P1 | P2 |
|---|---|---|
| Walk | A / D | ← / → |
| Jump | W | ↑ |
| Attack | F | , or Num1 |
| Parry | G | . or Num2 |
| Dash | H | / or Num3 |
| Cancel | S | ↓ |

Gamepads work in the prototype: the first pad is P1 and the second is P2. Use the stick or d-pad to move, A to jump, X to attack, B to parry, RB or Y to dash, and down to Cancel.
