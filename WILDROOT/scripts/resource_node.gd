extends StaticBody3D
class_name WildrootResourceNode

signal resource_harvested(resource_id: StringName, amount: int, remaining: int)
signal resource_depleted(resource_id: StringName)
signal resource_respawned(resource_id: StringName)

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
    _set_resource_visible(true)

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
    _depleted = bool(data.get("depleted", _remaining <= 0)) or _remaining <= 0
    _set_resource_visible(not _depleted)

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
    resource_harvested.emit(resource_id, quantity, _remaining)
    if _remaining <= 0:
        _depleted = true
        _set_resource_visible(false)
        resource_depleted.emit(resource_id)
        if respawn_seconds > 0.0:
            _respawn_after_delay()
    return quantity

func _set_resource_visible(is_visible: bool) -> void:
    for child in get_children():
        _set_child_visibility(child, is_visible)

func _set_child_visibility(node: Node, is_visible: bool) -> void:
    if node is VisualInstance3D:
        (node as VisualInstance3D).visible = is_visible
    elif node is CollisionShape3D:
        (node as CollisionShape3D).set_deferred("disabled", not is_visible)
    for child in node.get_children():
        _set_child_visibility(child, is_visible)

func _respawn_after_delay() -> void:
    await get_tree().create_timer(respawn_seconds).timeout
    if not is_inside_tree():
        return
    _remaining = amount_available
    _depleted = false
    _set_resource_visible(true)
    resource_respawned.emit(resource_id)
