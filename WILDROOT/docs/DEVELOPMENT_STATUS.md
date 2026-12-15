# WILDROOT — Development Status

## Repository location
This project currently lives in the WILDROOT folder inside the existing Anime-world-RPG repository. It is not a separate GitHub repository.

## Existing foundation
- project.godot — project settings and keyboard input actions.
- scenes/main.tscn — starter test scene with ground, player, inventory/crafting/farming HUD, touch controls, resource instances and three starter companion animals.
- scripts/game_manager.gd — basic game state placeholder.

## Player and core systems
- scenes/player.tscn — reusable capsule placeholder player, camera, survival and inventory nodes.
- scripts/player_controller.gd — world-aligned movement, facing, jump, sprint and forward resource interaction.
- scripts/survival_stats.gd — hunger, thirst, health, stamina and temperature values.
- scripts/inventory_manager.gd — item stacks, slot limits and save-data conversion.
- scripts/crafting_manager.gd — 15 starter recipes for tools, weapons, building pieces and crop seeds; HUD buttons are connected.
- scripts/farming_manager.gd and scenes/farm_plot.tscn — timed crop planting/harvesting, simple low-poly farm visuals and HUD controls; plots currently auto-place near the player.
- scripts/pet_companion.gd and scenes/pets/ — five low-poly placeholder pet species with individual food requirements; wolf, village dog and fox spawn in the starter area, and player interaction offers their preferred food.
- docs/EXPANDED_CONTENT_CATALOG.md — materials, equipment, home building, farming and named pet progression catalogue.
- docs/ITEMS_AND_RESOURCES.md — expanded stable IDs for seeds, crops, ores, processed materials and food.
- scripts/save_manager.gd — local JSON save/load helper.
- scripts/resource_node.gd — harvestable resource node base; connected to the player inventory.
- scenes/world_resources.tscn — two trees, one stone deposit, one berry bush and one fiber plant with collision shapes and respawn timers.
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

## Recently added
- Touch camera look is now added: drag on the right side of the screen to rotate the camera; movement direction follows the camera's horizontal facing. The left joystick and right-side action buttons remain available for multi-touch play.
- `scenes/forest_region.tscn` and `scripts/forest_region.gd` add the first 256 m × 256 m forest dressing pass: batched low-poly tree trunks/canopies, shrubs and rocks, with the start area and a central lane kept open. A 4.2 m dirt trail now runs along that lane, with a simple stone arch landmark beside its northern end. These are procedural placeholder visuals, not final art; the wider 4 km × 4 km world, collision on decorative vegetation, biome streaming and finished terrain remain future work.
- Save/Load buttons are connected to the HUD. Local JSON save data includes player position, survival values, inventory, planted crop data, tamed companion state/position, and each registered harvestable resource node's remaining quantity. Restore uses the scene node paths, so changing the saved scene hierarchy may require a save migration. Day/night time and resource respawn countdowns are not persisted.
- HUD now has a PETS roster panel listing each registered animal as WILD or YOUR COMPANION, showing its preferred food or approximate distance from the player. It refreshes while open. This is a basic roster, not a pet command/management system.
- Harvestable resource nodes now hide their mesh and disable their collision when depleted, then restore both after their configured respawn delay. Save restoration also reapplies the depleted/visible state. Each successful harvest emits a signal, and the HUD status line reports the collected amount, remaining amount, depletion and regrowth.
- `scripts/cooking_manager.gd` — starter cooking recipes require a crafted Campfire item; cooked berries, roasted carrots and trail porridge can be eaten to restore hunger. Cooking panel is connected to the HUD. This is a prototype inventory-based cooking loop; a placed fire and cooking animation are not included.
- Starter building placement now has a translucent preview, green/red validity feedback, a confirm/cancel flow, 90-degree rotation, ground footprint sampling to reject uneven ground, and overlap checks. Floors can snap edge-to-edge, while walls and doors snap to the perimeter of a nearby wooden floor. Five pieces are craftable. Pieces and chest contents are saved with position and rotation. A nearby chest panel supports one-item deposit/withdraw. All building visuals remain simple block placeholders; roof pieces, advanced terrain fitting and runtime save/load testing are still pending.

## Not implemented yet
- Final Rowan and Mira character models, rigs and animations.
- Production terrain, biome art, vegetation and world streaming.
- Free-look camera drag, crouch, map and inventory overlay are not implemented yet.
- Advanced building systems: assembled snapping between floor/wall/door/roof parts, placement on slopes, dismantling/recycling, and robust save migration are not implemented. Storage chests now have a basic nearby-access panel: one-item deposit/withdraw buttons, inventory-full checks on withdrawal, and chest contents included in building save data. This is prototype functionality and still needs runtime testing.
- Watering, farm-state save/load validation and final crop art. Farm plots now appear as simple low-poly soil patches with placeholder crop meshes; plot placement is automatic in a small grid near the player, not a free-placement building tool.
- Final animal models/animations and spawning ecology remain unfinished. Starter animals now have simple low-speed wandering inside a small home radius while untamed; tamed companions follow the player. Starter wolf, dog and fox placeholder scenes spawn in the test area and can be tamed when the required food is available. This is basic movement behavior, not advanced wildlife AI.
- NPC dialogue, wildlife AI, combat, dungeons and story chapters.
- Multiplayer.
- Android export configuration and release build.

## Verification status
The latest recorded completed GitHub Actions run before the current animal-wandering change imported the project and completed the Godot 4.3 Web export successfully. The animal-wandering workflow run was cancelled by a later push; it did not verify that change. The forest trail/landmark update also needs its own CI export check. Its separate GitHub Pages deployment step failed with HTTP 404 because GitHub Pages is not enabled/configured for the repository, so there is no verified live play link from that run. A newer run for resource HUD feedback is pending; check it before treating that change as CI-verified. CI export success does not prove on-device gameplay, touch behavior, save/load runtime correctness, Android performance or APK generation. The newest save changes still need a fresh CI run and in-game testing.

## Next implementation order
1. Verify pet/resource save-load changes, resource visuals and roster UI in CI and in a running Godot build.
2. Add food gathering and cooking so every starter pet can be tamed through normal play.
3. Improve animal obstacle avoidance and ecology; replace the procedural trail landmark with finished art later.
4. Test the building preview/rotation/overlap checks, chest deposit/withdraw, and building save/load in a running game; then improve modular wall/door/roof snapping and add dismantling.
5. Improve character models, animations and camera controls.

### Wooden roof starter piece
- Added a low-poly placeholder `wooden_roof` build piece (4m × 0.22m × 4m).
- Added crafting recipe: 8 wood + 2 fiber.
- Added the roof to the HUD crafting labels and building menu.
- Roof preview snaps above a nearby wooden floor foundation, aligned to that floor's rotation.
- This is a single flat roof panel prototype; pitched roofs, multi-panel roof coverage, wall-corner snapping, doorway openings, and runtime validation remain incomplete.

### Building dismantle prototype
- Added a HUD action to dismantle the nearest placed piece within 4m.
- Returns partial crafting materials after checking all required inventory stacks and slots first.
- Refuses to dismantle a chest while it contains stored items, preventing accidental loss.
- This remains a prototype; refund balance and runtime behavior need testing.

### Doorway and building controls update
- Wooden Door now creates two side posts and a top lintel instead of a solid blocking slab, leaving a walk-through opening in the built structure.
- Moved DISMANTLE NEAREST from the Inventory panel into HOME BUILDING so its status feedback is visible in the correct panel.
- Placement preview still uses a simple full-size translucent box for the door frame; visual preview does not yet match the final three-piece frame.
- No in-game runtime validation has been performed yet.

### Wooden window frame prototype
- Added craftable wooden_window frame: 4m wide, 3m high, using two vertical posts plus top and bottom rails; center remains open as a window aperture.
- Added snapping to nearby wooden floor perimeter, a crafting recipe (7 wood + 2 fiber), HOME BUILDING placement entry, and partial dismantle refund (3 wood).
- Preview remains a simple full rectangular placeholder and does not yet match the four-piece frame. No Godot runtime or phone validation has been performed.

### Building preview alignment and rotation
- Replaced the single-box placement ghost with a composite Node3D preview: wooden doors now preview as two posts plus lintel; wooden windows preview as two posts plus upper/lower rails. Other pieces retain a single-box ghost.
- Added a quarter-turn rotation offset so manual rotation is preserved when wall/door/window pieces snap to a floor edge. This is code-level only; verify in Godot and on a phone before treating placement as validated.

### Mobile building menu layout
- HOME BUILDING panel now uses a dedicated vertical ScrollContainer for all building-piece and action buttons, so the full list remains reachable on shorter mobile screens instead of overflowing the fixed panel.
- Panel height is 560 logical pixels with a 430-pixel options scroll area; actual scaling and touch behavior still require device testing.

### Wooden corner post connector
- Added a craftable decorative wooden corner post (3 wood) that snaps to one of the four corners of a nearby wooden floor and aligns with the floor rotation.
- The post is visual-only (no collision) so it can dress the junction between perpendicular wall ends without blocking later wall placement. It cannot be placed without a floor snap; dismantling refunds 1 wood.
- Added the item to the crafting and HOME BUILDING menus. Preview uses the post's simple box shape. Runtime placement, overlap behavior and save/load still require Godot and device testing.
