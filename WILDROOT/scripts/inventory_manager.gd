extends Node
class_name WildrootInventory

signal inventory_changed
signal item_added(item_id: StringName, amount: int)
signal item_removed(item_id: StringName, amount: int)

@export_range(1, 200) var slot_limit: int = 24
@export_range(1, 999) var stack_limit: int = 99

## Dictionary format: { StringName item_id: int quantity }
var items: Dictionary = {}

func add_item(item_id: StringName, amount: int = 1) -> bool:
    if item_id == &"" or amount <= 0:
        return false
    if not items.has(item_id) and items.size() >= slot_limit:
        return false
    var current := int(items.get(item_id, 0))
    if current + amount > stack_limit:
        return false
    items[item_id] = current + amount
    item_added.emit(item_id, amount)
    inventory_changed.emit()
    return true

func remove_item(item_id: StringName, amount: int = 1) -> bool:
    if amount <= 0 or not items.has(item_id):
        return false
    var current := int(items[item_id])
    if current < amount:
        return false
    var remaining := current - amount
    if remaining == 0:
        items.erase(item_id)
    else:
        items[item_id] = remaining
    item_removed.emit(item_id, amount)
    inventory_changed.emit()
    return true

func has_item(item_id: StringName, amount: int = 1) -> bool:
    return amount > 0 and int(items.get(item_id, 0)) >= amount

func get_item_count(item_id: StringName) -> int:
    return int(items.get(item_id, 0))

func get_used_slots() -> int:
    return items.size()

func get_remaining_slots() -> int:
    return maxi(0, slot_limit - items.size())

func clear_inventory() -> void:
    items.clear()
    inventory_changed.emit()

func get_save_data() -> Dictionary:
    var save_items: Dictionary = {}
    for item_id in items:
        save_items[String(item_id)] = int(items[item_id])
    return {"items": save_items}

func load_save_data(data: Dictionary) -> void:
    items.clear()
    var saved_items: Dictionary = data.get("items", {})
    for key in saved_items:
        var quantity := clampi(int(saved_items[key]), 0, stack_limit)
        if quantity > 0 and items.size() < slot_limit:
            items[StringName(key)] = quantity
    inventory_changed.emit()
