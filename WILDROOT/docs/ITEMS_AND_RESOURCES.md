# WILDROOT — Starter Items and Resources

## Resource IDs
Use these exact lowercase IDs consistently in inventory, crafting, harvesting, quests and save data.

| ID | Display name | Category | Initial source |
|---|---|---|---|
| wood | Wood | Resource | Fallen branches / trees |
| stone | Stone | Resource | Rock deposits |
| fiber | Plant Fiber | Resource | Grass / plants |
| berry | Wild Berries | Food | Berry bushes |
| raw_meat | Raw Meat | Food / Pet Food | Later wildlife system |
| cooked_meat | Cooked Meat | Food / Pet Food | Cooking station |
| wheat_seeds | Wheat Seeds | Seed | Crafting / traders |
| carrot_seeds | Carrot Seeds | Seed | Crafting / traders |
| berry_seeds | Berry Seeds | Seed | Crafting / traders |
| wheat | Wheat | Crop | Farm plots |
| carrot | Carrot | Crop / Food | Farm plots |
| berry_bush | Berry Harvest | Crop / Food | Farm plots |
| copper_ore | Copper Ore | Ore | Later mining regions |
| iron_ore | Iron Ore | Ore | Later mining regions |
| coal | Coal | Ore / Fuel | Later mining regions |
| copper_ingot | Copper Ingot | Processed Material | Smelting station |
| iron_ingot | Iron Ingot | Processed Material | Smelting station |
| cloth | Cloth | Crafting Material | Later crafting station |
| leather | Leather | Crafting Material | Later wildlife system |
| rope | Rope | Crafting Material | Later crafting station |
| clean_water | Clean Water | Consumable | Safe water source |
| campfire | Campfire | Placeable | Crafting |
| wooden_chest | Wooden Chest | Placeable | Crafting |
| basic_shelter | Basic Shelter | Placeable | Crafting |
| workbench | Workbench | Placeable | Crafting |

## Initial balancing
- Inventory starts empty and has 24 item slots.
- Each item stack has a maximum of 99.
- Resource nodes must stop yielding items when depleted.
- Harvesting fails safely when the inventory is full.
- Recipe costs live in the crafting manager script.

## Future item categories
Food: cooked fish, cooked meat, vegetables.
Tools: stone axe, stone pickaxe, fishing rod, shovel, harvesting sickle.
Clothing: basic outfit, cold-weather outfit, desert outfit.
Building: walls, floors, doors, roof pieces, storage.
Materials: ore, ingots, cloth, leather.
Quest items: keys, journal pages, ancient fragments.

## Content rule
Never silently change a saved item ID. If an ID must change, add a save migration that converts old IDs to new IDs.
