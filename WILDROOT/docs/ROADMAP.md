# WILDROOT Development Roadmap

## Phase 0 — Project foundation
- [x] Create a separate WILDROOT folder in GitHub.
- [x] Add project configuration and starter scene.
- [x] Record design scope and honest status.
- [ ] Open and validate in a compatible Godot editor/build environment.

## Phase 1 — Playable prototype
- [ ] Player movement and camera.
- [ ] Small test landscape with collision.
- [ ] Basic interaction prompt.
- [ ] Save/load of player position and basic state.

## Phase 2 — Survival loop
- [ ] Health, stamina, hunger, thirst.
- [ ] Resource gathering.
- [ ] Inventory and basic crafting.
- [ ] Food and water interactions.

## Phase 3 — World systems
- [ ] Modular terrain regions and biome transitions.
- [ ] Day/night and weather.
- [ ] Wildlife and basic NPC behavior.
- [ ] Performance profiling and optimization.

## Phase 4 — Building and progression
- [ ] Base building.
- [ ] Farming, cooking, fishing, and mining.
- [ ] Skills, equipment, and quests.
- [ ] Caves, ruins, and dungeons.

## Phase 5 — Content and release preparation
- [ ] Character options and customization.
- [ ] Additional regions and story content.
- [ ] Audio, menus, accessibility, and localization.
- [ ] Device testing, bug fixing, and Android export.

## Phase 6 — Multiplayer (later)
- [ ] Choose networking architecture.
- [ ] Server/security design.
- [ ] Multiplayer prototype only after single-player is stable.

**Status rule:** Mark a task complete only after its implementation has been opened, run, and checked in a suitable build environment.


## Building system progress (code added; validation pending)
- [x] Basic wooden floor, wall, door, window, roof, chest, and corner-post building entries.
- [x] Composite door/window previews and quarter-turn rotation handling.
- [x] Snap wooden pieces to nearby floor edges and corners.
- [x] Add a two-slope gabled wooden roof with a ridge cap; align the eaves to the top of the wall frame.
- [x] Allow perpendicular wall/frame ends to meet at shared corners while still rejecting parallel overlaps and unrelated intersections.
- [x] Ignore only the supporting floor/perimeter wall pieces during roof overlap checks, while keeping other obstacles blocking placement.
- [x] Aim resource/pet interaction from the active camera direction so touch camera-look and interaction targeting stay aligned.
- [x] Show resource collection and pet-taming results in the on-screen HUD instead of relying only on debug output.
- [x] Add a camera-targeted on-screen prompt for nearby resources and untamed pets; reuse the same raycast target for the Interact action.
- [ ] Validate roof joins, wall-corner seams, rotation, overlap rejection, and save/load in Godot runtime.
- [ ] Test touch placement and performance on the target Android phone.

**Latest code note (2026-12-15):** Build #100 and Build #103 successfully imported the project and exported the Web artifact; both deploy jobs failed with GitHub Pages 404 because Pages is not enabled for this repository. Build #99 was cancelled before checkout. Contextual interaction prompts and HUD feedback are now committed; Build #103 predates the latest prompt commits, so those changes still need a fresh CI run and Godot runtime validation. The roof, wall-corner, camera-directed building preview, and camera-aimed interaction updates are committed, but still require in-game validation. Enable GitHub Pages in repository Settings → Pages → Build and deployment → Source: GitHub Actions to publish the Web build. The code-level checklist above is not a claim of runtime or Android validation.
