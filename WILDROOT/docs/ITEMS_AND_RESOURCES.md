# WILDROOT — Starter Items and Resources

## Resource IDs
Use these exact lowercase IDs consistently in inventory, crafting, harvesting, quests and save data.

| ID | Display name | Category | Initial source |
|---|---|---|---|
| wood | Wood | Resource | Fallen branches / trees |
| stone | Stone | Resource | Rock deposits |
| fiber | Plant Fiber | Resource | Grass / plants |
| berry | Wild Berries | Food | Berry bushes |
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
Tools: stone axe, pickaxe, fishing rod.
Clothing: basic outfit, cold-weather outfit, desert outfit.
Building: walls, floors, doors, roof pieces, storage.
Materials: ore, ingots, cloth, leather.
Quest items: keys, journal pages, ancient fragments.

## Content rule
Never silently change a saved item ID. If an ID must change, add a save migration that converts old IDs to new IDs.
