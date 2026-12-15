extends Node
class_name WildrootCraftingManager

signal crafting_succeeded(recipe_id: StringName)
signal crafting_failed(recipe_id: StringName, reason: String)

## Recipes use stable item IDs shared with inventory, quests and save files.
const RECIPES := {
    &"campfire": {"inputs": {&"wood": 5, &"stone": 3}, "output": {&"campfire": 1}},
    &"wooden_chest": {"inputs": {&"wood": 8}, "output": {&"wooden_chest": 1}},
    &"basic_shelter": {"inputs": {&"wood": 12, &"fiber": 6}, "output": {&"basic_shelter": 1}},
    &"workbench": {"inputs": {&"wood": 10, &"stone": 4}, "output": {&"workbench": 1}},
    &"stone_axe": {"inputs": {&"wood": 3, &"stone": 5, &"fiber": 2}, "output": {&"stone_axe": 1}},
    &"stone_pickaxe": {"inputs": {&"wood": 3, &"stone": 7, &"fiber": 2}, "output": {&"stone_pickaxe": 1}},
    &"wooden_spear": {"inputs": {&"wood": 4, &"fiber": 2}, "output": {&"wooden_spear": 1}},
    &"simple_bow": {"inputs": {&"wood": 5, &"fiber": 4}, "output": {&"simple_bow": 1}},
    &"wooden_wall": {"inputs": {&"wood": 6}, "output": {&"wooden_wall": 1}},
    &"wooden_window": {"inputs": {&"wood": 7, &"fiber": 2}, "output": {&"wooden_window": 1}},
    &"wooden_corner_post": {"inputs": {&"wood": 3}, "output": {&"wooden_corner_post": 1}},
    &"wooden_floor": {"inputs": {&"wood": 4}, "output": {&"wooden_floor": 1}},
    &"wooden_door": {"inputs": {&"wood": 5, &"fiber": 1}, "output": {&"wooden_door": 1}},
    &"wooden_roof": {"inputs": {&"wood": 8, &"fiber": 2}, "output": {&"wooden_roof": 1}},
    &"farm_plot": {"inputs": {&"wood": 3, &"fiber": 4}, "output": {&"farm_plot": 1}},
    &"wheat_seeds": {"inputs": {&"berry": 2}, "output": {&"wheat_seeds": 3}},
    &"carrot_seeds": {"inputs": {&"berry": 2}, "output": {&"carrot_seeds": 2}},
    &"berry_seeds": {"inputs": {&"berry": 3}, "output": {&"berry_seeds": 2}}
}

func craft(recipe_id: StringName, inventory: WildrootInventory) -> bool:
    if not is_instance_valid(inventory):
        crafting_failed.emit(recipe_id, "Inventory reference is missing.")
        return false
    if not RECIPES.has(recipe_id):
        crafting_failed.emit(recipe_id, "Unknown recipe.")
        return false

    var recipe: Dictionary = RECIPES[recipe_id]
    var inputs: Dictionary = recipe["inputs"]
    var outputs: Dictionary = recipe["output"]

    for item_id in inputs:
        if not inventory.has_item(item_id, int(inputs[item_id])):
            crafting_failed.emit(recipe_id, "Not enough materials.")
            return false

    # Check all output stacks and free slots before removing any ingredients.
    var new_slots := 0
    for item_id in outputs:
        var output_amount := int(outputs[item_id])
        var current_amount := inventory.get_item_count(item_id)
        if current_amount + output_amount > inventory.stack_limit:
            crafting_failed.emit(recipe_id, "Output stack is full.")
            return false
        if current_amount == 0:
            new_slots += 1
    if new_slots > inventory.get_remaining_slots():
        crafting_failed.emit(recipe_id, "Inventory is full.")
        return false

    for item_id in inputs:
        inventory.remove_item(item_id, int(inputs[item_id]))
    for item_id in outputs:
        inventory.add_item(item_id, int(outputs[item_id]))

    crafting_succeeded.emit(recipe_id)
    return true

func get_recipe_list() -> Array[StringName]:
    var result: Array[StringName] = []
    for recipe_id in RECIPES:
        result.append(recipe_id)
    return result
