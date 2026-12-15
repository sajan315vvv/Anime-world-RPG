# WILDROOT: SURVIVAL FRONTIER

A separate game project stored inside this repository. It does not modify the existing Anime-world-RPG project files.

## Project status
**Early playable-systems prototype — not a finished game or APK.**

This folder starts the WILDROOT project with its own Godot project configuration, main scene, starter script, design brief, and development roadmap.

## Display format
- One landscape aspect ratio only: **16:9**.
- Base viewport: **1280 × 720** (16:9). No alternate aspect-ratio presets are planned.

## Target
- Single-player first; multiplayer is a later phase.
- Large survival sandbox with multiple biomes, exploration, crafting, building, wildlife, NPCs, quests, and dungeons.
- Expandable world design, planned around a 4 km × 4 km target.
- Mobile performance must be tested on suitable hardware before setting final graphics targets.

## Project files
- `project.godot` — project settings and input actions.
- `scenes/main.tscn` — starter main scene.
- `scripts/game_manager.gd` — game-state controller.
- `scripts/building_manager.gd` — modular building placement, preview, roof and save/load logic.
- `docs/GAME_DESIGN.md` — design requirements.
- `docs/ROADMAP.md` — phased development plan.

## Important limitation
The files are saved to GitHub, but this does not mean the game is complete, compiled, or tested. A compatible Godot build environment is still required to run and package it. Do not install or run a heavy editor on the user's phone.


## Cloud Web build (phone-friendly testing path)

A GitHub Actions workflow is provided at `.github/workflows/wildroot-web.yml`.
It uses a remote Godot 4.3 build container to import the project and export the Web preset to `WILDROOT/build`, then attempts to publish that build with GitHub Pages.

### One-time repository setting
In the repository's **Settings → Pages**, set the build/deployment source to **GitHub Actions**. The workflow requires Pages deployment permission. The first run may fail at deployment if Pages is not enabled or the repository's Actions permissions block the workflow.

### Important
- No Godot editor is required on the user's phone.
- A successful Actions export creates a downloadable Web artifact. Publishing a playable browser link additionally requires GitHub Pages to be enabled.
- This is an early Web export path, not proof that every 3D feature works in mobile browsers.
- Mobile browser compatibility and performance must be tested on the target phone.
