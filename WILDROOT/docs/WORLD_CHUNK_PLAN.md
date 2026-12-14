# WILDROOT — World Chunk and Region Streaming Plan

## World target
- Planned playable footprint: 4 km × 4 km (16 km²).
- The world is one connected landscape, not ten separate level-select maps.
- Biome names describe regions within that connected landscape.

## Chunk layout proposal
- Start with a 250 m × 250 m logical chunk grid.
- A 4 km side contains 16 chunks; full target is 16 × 16 = 256 chunks.
- Load the player's current chunk and nearby chunks.
- Unload distant non-persistent scenery and wildlife.
- Keep persistent player-built structures and world-state changes in save data.

## Streaming rings
- Near ring: detailed terrain props, nearby wildlife, interactables.
- Middle ring: simplified scenery and low-frequency simulation.
- Far ring: terrain silhouette and distant landmarks only.
- Exact ring distances must be profiled on target hardware; do not assume a fixed radius works on every device.

## Region planning
1. Deep Forest — starter resources and safe learning area.
2. Grassland — open travel and early farming.
3. River and Lake — water and fishing.
4. Village — NPCs, traders and quests.
5. Snow Mountains — cold-weather progression.
6. Desert — heat and scarce water.
7. Abandoned City — exploration and salvage.
8. Caves and Dungeons — contained challenge spaces.
9. Volcano — late-game environmental challenge.
10. Sea and Islands — boats and remote exploration.

## Persistence rules
- Save changes to placed buildings, opened containers, harvested resource nodes and quest states.
- Use stable IDs for persistent objects.
- Do not save every decorative object.
- Keep chunk save files versioned so the format can evolve.

## Performance rules
- Use level of detail for distant meshes.
- Use visibility ranges for small props.
- Pool frequently spawned objects where profiling proves it helps.
- Limit active NPC and wildlife AI by distance.
- Avoid loading the entire 16 km² scene tree at once.

## Development order
1. Build and profile one small test region.
2. Add player spawn and basic navigation.
3. Implement chunk enter/exit events.
4. Add save/load for persistent objects.
5. Expand the grid and populate biomes gradually.

## Status
Architecture plan only. A chunk streamer, terrain assets, and performance benchmarks have not yet been implemented.
