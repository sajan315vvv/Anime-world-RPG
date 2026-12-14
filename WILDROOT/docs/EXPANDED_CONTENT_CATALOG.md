# WILDROOT — Expanded Materials, Gear, Building, Farming & Companions

This is the content catalogue and progression target. Items listed here are design entries; they become playable only after their models, scenes, UI and save integration are implemented and tested.

## Gatherable materials
- Wood: trees and fallen branches.
- Stone: surface rock deposits.
- Plant fiber: grass and shrubs.
- Berries: berry bushes; food and seed exchange.
- Raw meat: wildlife food source, added later with non-graphic wildlife systems.
- Hide and animal fiber: later wildlife drops.
- Copper ore, iron ore, coal, silver ore and crystal: later caves/mining regions.
- Copper ingot, iron ingot, cloth, leather, rope and planks: later processing stations.
- Fresh water: rivers and lakes; clean water: boiled or filtered.

## Tools and equipment
- Stone axe, stone pickaxe, fishing rod, shovel and harvesting sickle.
- Wooden spear and simple bow are fictional in-game equipment recipes.
- Later tiers: copper, iron, steel and rare crystal equipment.
- Clothing sets: traveller, forest, cold-weather and desert outfits.
- Gear tiers must have different durability, crafting cost and unlock requirements.

## Home and building
- Craftable starter pieces: basic shelter, campfire, chest, workbench, wooden floor, wall and door.
- Later pieces: roof, window, fence, gate, stone foundation, stone wall, storage rack, bed and cooking station.
- Building placement must snap to a grid, check collisions, spend materials only after valid placement, and save placed structures.

## Farming and cooking
- Prepare a farm plot, plant seeds, wait for crop growth, harvest, then cook or store food.
- Starter crops: wheat, carrot and berry bush.
- Planned later crops: potato, corn, pumpkin, cabbage and medicinal herbs.
- Future farm loop: water, growth stages, harvest, seed return and weather effects.
- Food provides different hunger and hydration values.

## Tameable companions
Companions are optional helpers, not required for story progress. Each animal has its own name, favourite food, taming amount and role.

| Pet ID | Display name | Preferred food | Taming food | Role |
|---|---|---|---:|---|
| forest_wolf | Ash — Forest Wolf | raw_meat | 3 | Follows and warns of nearby wildlife |
| village_dog | Milo — Village Dog | cooked_meat | 2 | Follows and helps find home |
| red_fox | Ember — Red Fox | berry | 4 | Finds nearby berry bushes |
| mountain_dog | Brin — Mountain Dog | cooked_meat | 3 | Companion for cold regions |
| forest_deer | Fern — Forest Deer | berry | 5 | Calm travel companion |

Taming uses a peaceful food-offering interaction. A companion should have a distinct model, idle/follow animation, name label, follow distance, owner link and saved tame state. Do not make every animal behave identically.

## Content and performance rules
- Add content in packs: starter forest pack, village pack, mountain pack, desert pack, coast pack, cave/mining pack, farming pack and companion pack.
- Each pack should include materials, world props, at least one activity, recipes and a small quest.
- Use reusable low-poly models and shared materials; keep mobile texture sizes and visible animal counts controlled.
- Stable item IDs must never be silently renamed because saves, quests and recipes depend on them.
- This catalogue is not a claim that all listed models, animals, weapons or systems are already in the game.
