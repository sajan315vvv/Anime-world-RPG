# WILDROOT — Development Status

## Repository location
This project currently lives in the WILDROOT folder inside the existing Anime-world-RPG repository. It is not a separate GitHub repository.

## Existing foundation
- project.godot — project settings and keyboard input actions.
- scenes/main.tscn — starter test scene with ground, player, HUD, touch controls and resource instances.
- scripts/game_manager.gd — basic game state placeholder.

## Player and core systems
- scenes/player.tscn — reusable capsule placeholder player, camera, survival and inventory nodes.
- scripts/player_controller.gd — world-aligned movement, facing, jump, sprint and forward resource interaction.
- scripts/survival_stats.gd — hunger, thirst, health, stamina and temperature values.
- scripts/inventory_manager.gd — item stacks, slot limits and save-data conversion.
- scripts/crafting_manager.gd — initial starter recipes.
- scripts/save_manager.gd — local JSON save/load helper.
- scripts/resource_node.gd — harvestable resource node base; connected to the player inventory.
- scenes/world_resources.tscn — two trees yielding wood and one stone deposit, with collision shapes and respawn timers.
- scripts/world_interactable.gd — reusable interaction base.
- scripts/day_night_cycle.gd — basic time and sun-light cycle.
- scripts/quest_manager.gd — starter quest progress tracking.

## Design documents
- docs/GAME_DESIGN.md
- docs/ROADMAP.md
- docs/CONTROLS_AND_UI.md
- docs/WORLD_CHUNK_PLAN.md
- docs/ITEMS_AND_RESOURCES.md
- docs/QUEST_AND_PROGRESSION.md

## Not implemented yet
- Final Rowan and Mira character models, rigs and animations.
- Production terrain, biome art, vegetation and world streaming.
- Free-look camera drag, crouch, map and inventory overlay are not implemented yet.
- Complete building placement and persistence.
- NPC dialogue, wildlife AI, combat, dungeons and story chapters.
- Multiplayer.
- Android export configuration and release build.

## Verification status
Files have been written to GitHub, but this environment has not run the project in Godot. No claim of successful engine import, runtime testing, Android performance testing or APK generation is made. Validate each milestone in a suitable Godot 4 environment before treating it as working.

## Next implementation order
1. Add an inventory/crafting HUD and connect the crafting manager.
2. Integrate and check the day/night cycle in the main scene.
3. Add save/load UI and persistence checks.
4. Build one small terrain region with ground variation, grass and paths.
5. Add gathering plants and more resource types.
