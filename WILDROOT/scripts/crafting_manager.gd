extends Node
class_name WildrootCraftingManager

signal crafting_succeeded(recipe_id: StringName)
signal crafting_failed(recipe_id: StringName, reason: String)

## Early recipe table. Item IDs are StringNames shared with inventory.
const RECIPES := {
    &"campfire": {
        "inputs": {&"wood": 5, &"stone": 3},
        "output": {&"campfire": 1}
    },
    &"wooden_chest": {
        "inputs": {&"wood": 8},
        "output": {&"wooden_chest": 1}
    },
    &"basic_shelter": {
        "inputs": {&"wood": 12, &"fiber": 6},
        "output": {&"basic_shelter": 1}
    },
    &"workbench": {
        "inputs": {&"wood": 10, &"stone": 4},
        "output": {&"workbench": 1}
    }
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

    for item_id in outputs:
        var output_amount := int(outputs[item_id])
        var current_amount := inventory.get_item_count(item_id)
        if current_amount + output_amount > inventory.stack_limit:
            if current_amount == 0 and inventory.get_remaining_slots() <= 0:
                crafting_failed.emit(recipe_id, "Inventory is full.")
                return false
            crafting_failed.emit(recipe_id, "Output stack is full.")
            return false

    for item_id in inputs:
        inventory.remove_item(item_id, int(inputs[item_id]))
    for item_id in outputs:
        if not inventory.add_item(item_id, int(outputs[item_id])):
            push_error("Crafting rollback required; inventory changed during craft.")
            crafting_failed.emit(recipe_id, "Inventory changed during crafting.")
            return false

    crafting_succeeded.emit(recipe_id)
    return true

func get_recipe_list() -> Array[StringName]:
    var result: Array[StringName] = []
    for recipe_id in RECIPES:
        result.append(recipe_id)
    return result
