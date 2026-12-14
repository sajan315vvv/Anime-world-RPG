extends Node
class_name WildrootCookingManager

signal cooking_succeeded(food_id: StringName)
signal cooking_failed(recipe_id: StringName, reason: String)
signal food_eaten(food_id: StringName, hunger_restored: float)

## Simple starter cooking. A crafted campfire must be carried in the inventory.
const RECIPES := {
    &"berry_bake": {
        "inputs": {&"berry": 2, &"wood": 1},
        "output": &"cooked_berries"
    },
    &"roasted_carrot": {
        "inputs": {&"carrot": 2, &"wood": 1},
        "output": &"roasted_carrots"
    },
    &"trail_porridge": {
        "inputs": {&"wheat": 1, &"berry": 1},
        "output": &"trail_porridge"
    }
}

const FOOD_VALUES := {
    &"cooked_berries": 18.0,
    &"roasted_carrots": 28.0,
    &"trail_porridge": 35.0
}

func cook(recipe_id: StringName, inventory: WildrootInventory) -> bool:
    if not is_instance_valid(inventory):
        cooking_failed.emit(recipe_id, "Inventory reference is missing.")
        return false
    if not inventory.has_item(&"campfire", 1):
        cooking_failed.emit(recipe_id, "Craft and carry a Campfire first.")
        return false
    if not RECIPES.has(recipe_id):
        cooking_failed.emit(recipe_id, "Unknown cooking recipe.")
        return false

    var recipe: Dictionary = RECIPES[recipe_id]
    var inputs: Dictionary = recipe["inputs"]
    var output_id: StringName = recipe["output"]
    for item_id in inputs:
        if not inventory.has_item(item_id, int(inputs[item_id])):
            cooking_failed.emit(recipe_id, "Not enough ingredients.")
            return false

    var current := inventory.get_item_count(output_id)
    if current >= inventory.stack_limit:
        cooking_failed.emit(recipe_id, "Food stack is full.")
        return false
    if current == 0 and inventory.get_remaining_slots() <= 0:
        cooking_failed.emit(recipe_id, "Inventory is full.")
        return false

    for item_id in inputs:
        if not inventory.remove_item(item_id, int(inputs[item_id])):
            cooking_failed.emit(recipe_id, "Could not consume ingredients.")
            return false
    if not inventory.add_item(output_id, 1):
        cooking_failed.emit(recipe_id, "Could not store cooked food.")
        return false

    cooking_succeeded.emit(output_id)
    return true

func eat(food_id: StringName, inventory: WildrootInventory, stats: WildrootSurvivalStats) -> bool:
    if not is_instance_valid(inventory) or not is_instance_valid(stats):
        return false
    if not FOOD_VALUES.has(food_id):
        return false
    if not inventory.remove_item(food_id, 1):
        return false
    var restored := float(FOOD_VALUES[food_id])
    stats.restore_food(restored)
    food_eaten.emit(food_id, restored)
    return true
