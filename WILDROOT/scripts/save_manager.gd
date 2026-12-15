extends Node
class_name WildrootSaveManager

signal save_completed
signal save_failed(reason: String)
signal load_completed(save_data: Dictionary)
signal load_failed(reason: String)

const SAVE_PATH := "user://wildroot_save.json"
const SAVE_VERSION := 2

func save_game(survival: WildrootSurvivalStats, inventory: WildrootInventory,
        player: Node3D = null, farming: WildrootFarmingManager = null,\n        building: WildrootBuildingManager = null) -> bool:
    if not is_instance_valid(survival) or not is_instance_valid(inventory):
        save_failed.emit("Required game data component is missing.")
        return false

    var data := {
        "version": SAVE_VERSION,
        "survival": {
            "health": survival.health,
            "hunger": survival.hunger,
            "thirst": survival.thirst,
            "stamina": survival.stamina,
            "temperature": survival.temperature
        },
        "inventory": inventory.get_save_data(),
        "farming": farming.get_save_data() if is_instance_valid(farming) else {},\n        "buildings": building.get_save_data() if is_instance_valid(building) else {},
        "pets": _collect_group_save_data("wildroot_pets"),
        "resources": _collect_group_save_data("wildroot_resources"),
        "player": {}
    }

    if is_instance_valid(player):
        data["player"] = {
            "position": [player.global_position.x, player.global_position.y, player.global_position.z],
            "rotation_y": player.rotation.y
        }

    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        save_failed.emit("Could not open save file for writing.")
        return false
    file.store_string(JSON.stringify(data, "\t"))
    file.close()
    save_completed.emit()
    return true

func _collect_group_save_data(group_name: StringName) -> Dictionary:
    var saved: Dictionary = {}
    for node in get_tree().get_nodes_in_group(group_name):
        if not is_instance_valid(node) or not node.has_method("get_save_data"):
            continue
        saved[String(node.get_path())] = node.call("get_save_data")
    return saved

func load_game() -> Dictionary:
    if not FileAccess.file_exists(SAVE_PATH):
        load_failed.emit("No save file exists yet.")
        return {}
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        load_failed.emit("Could not open save file.")
        return {}
    var raw_text := file.get_as_text()
    file.close()
    var parsed: Variant = JSON.parse_string(raw_text)
    if typeof(parsed) != TYPE_DICTIONARY:
        load_failed.emit("Save file is invalid.")
        return {}
    var data: Dictionary = parsed
    if not int(data.get("version", 0)) in [1, SAVE_VERSION]:
        load_failed.emit("Save version is not supported.")
        return {}
    load_completed.emit(data)
    return data

func apply_save(data: Dictionary, survival: WildrootSurvivalStats,
        inventory: WildrootInventory, player: Node3D = null,
        farming: WildrootFarmingManager = null,
        building: WildrootBuildingManager = null) -> bool:
    if data.is_empty() or not is_instance_valid(survival) or not is_instance_valid(inventory):
        return false

    var survival_data: Dictionary = data.get("survival", {})
    survival.health = clampf(float(survival_data.get("health", 100.0)), 0.0, survival.max_health)
    survival.hunger = clampf(float(survival_data.get("hunger", 100.0)), 0.0, 100.0)
    survival.thirst = clampf(float(survival_data.get("thirst", 100.0)), 0.0, 100.0)
    survival.stamina = clampf(float(survival_data.get("stamina", 100.0)), 0.0, 100.0)
    survival.temperature = clampf(float(survival_data.get("temperature", 50.0)), 0.0, 100.0)
    inventory.load_save_data(data.get("inventory", {}))
    if is_instance_valid(farming):
        farming.load_save_data(data.get("farming", {}))
    if is_instance_valid(building):
        building.load_save_data(data.get("buildings", {}))

    if is_instance_valid(player):
        var player_data: Dictionary = data.get("player", {})
        var position_data: Array = player_data.get("position", [])
        if position_data.size() == 3:
            player.global_position = Vector3(float(position_data[0]), float(position_data[1]), float(position_data[2]))
        player.rotation.y = float(player_data.get("rotation_y", 0.0))

    _restore_group_save_data(data.get("pets", {}), "wildroot_pets", player)
    _restore_group_save_data(data.get("resources", {}), "wildroot_resources")

    survival.stat_changed.emit(&"health", survival.health)
    survival.stat_changed.emit(&"hunger", survival.hunger)
    survival.stat_changed.emit(&"thirst", survival.thirst)
    survival.stat_changed.emit(&"stamina", survival.stamina)
    survival.stat_changed.emit(&"temperature", survival.temperature)
    return true

func _restore_group_save_data(saved: Dictionary, group_name: StringName, player: Node3D = null) -> void:
    for node_path in saved:
        var node := get_tree().root.get_node_or_null(NodePath(String(node_path)))
        if not is_instance_valid(node) or not node.is_in_group(group_name):
            continue
        var node_data: Dictionary = saved[node_path]
        if group_name == &"wildroot_pets":
            if node.has_method("load_save_data"):
                node.call("load_save_data", node_data, player)
        elif node.has_method("load_save_data"):
            node.call("load_save_data", node_data)
