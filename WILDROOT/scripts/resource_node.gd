extends StaticBody3D
class_name WildrootResourceNode

signal resource_depleted(resource_id: StringName)

@export var resource_id: StringName = &"wood"
@export_range(1, 999) var amount_available: int = 5
@export_range(1, 99) var amount_per_harvest: int = 1
@export var required_tool: StringName = &""
@export var respawn_seconds: float = 0.0

var _remaining: int
var _depleted: bool = false

func _ready() -> void:
    add_to_group("wildroot_resources")
    _remaining = amount_available

func get_save_data() -> Dictionary:
    return {
        "resource_id": String(resource_id),
        "remaining": _remaining,
        "depleted": _depleted
    }

func load_save_data(data: Dictionary) -> void:
    if StringName(data.get("resource_id", "")) != resource_id:
        return
    _remaining = clampi(int(data.get("remaining", amount_available)), 0, amount_available)
    _depleted = bool(data.get("depleted", _remaining <= 0))
    if _remaining <= 0:
        _depleted = true

func can_harvest(inventory: WildrootInventory) -> bool:
    if _depleted or _remaining <= 0:
        return false
    if required_tool != &"":
        return inventory.has_item(required_tool, 1)
    return true

func harvest(inventory: WildrootInventory) -> int:
    if not is_instance_valid(inventory) or not can_harvest(inventory):
        return 0
    var quantity := mini(amount_per_harvest, _remaining)
    if not inventory.add_item(resource_id, quantity):
        return 0
    _remaining -= quantity
    if _remaining <= 0:
        _depleted = true
        resource_depleted.emit(resource_id)
        if respawn_seconds > 0.0:
            _respawn_after_delay()
    return quantity

func _respawn_after_delay() -> void:
    await get_tree().create_timer(respawn_seconds).timeout
    _remaining = amount_available
    _depleted = false
