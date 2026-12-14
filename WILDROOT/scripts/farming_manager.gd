extends Node
class_name WildrootFarmingManager

signal crop_planted(plot_id: int, crop_id: StringName)
signal crop_harvested(plot_id: int, crop_id: StringName, amount: int)
signal crop_failed(plot_id: int, reason: String)

## Data-driven starter crops. World plot visuals and watering UI come in a later scene milestone.
const CROPS := {
    &"wheat": {"seed": &"wheat_seeds", "grow_seconds": 180.0, "yield": 4},
    &"carrot": {"seed": &"carrot_seeds", "grow_seconds": 150.0, "yield": 3},
    &"berry_bush": {"seed": &"berry_seeds", "grow_seconds": 240.0, "yield": 5}
}

var plots: Dictionary = {}
var _next_plot_id: int = 1

func plant_crop(inventory: WildrootInventory, crop_id: StringName) -> int:
    if not is_instance_valid(inventory):
        crop_failed.emit(-1, "Inventory reference is missing.")
        return -1
    if not CROPS.has(crop_id):
        crop_failed.emit(-1, "Unknown crop.")
        return -1
    var seed_id: StringName = CROPS[crop_id]["seed"]
    if not inventory.remove_item(seed_id, 1):
        crop_failed.emit(-1, "You need the matching seed.")
        return -1
    var plot_id := _next_plot_id
    _next_plot_id += 1
    plots[plot_id] = {
        "crop_id": crop_id,
        "planted_at": Time.get_unix_time_from_system(),
        "ready": false
    }
    crop_planted.emit(plot_id, crop_id)
    return plot_id

func is_ready(plot_id: int) -> bool:
    if not plots.has(plot_id):
        return false
    var plot: Dictionary = plots[plot_id]
    var crop: Dictionary = CROPS[plot["crop_id"]]
    return Time.get_unix_time_from_system() - int(plot["planted_at"]) >= float(crop["grow_seconds"])

func harvest_crop(inventory: WildrootInventory, plot_id: int) -> int:
    if not is_instance_valid(inventory) or not plots.has(plot_id):
        crop_failed.emit(plot_id, "Plot or inventory not found.")
        return 0
    if not is_ready(plot_id):
        crop_failed.emit(plot_id, "Crop is still growing.")
        return 0
    var crop_id: StringName = plots[plot_id]["crop_id"]
    var amount := int(CROPS[crop_id]["yield"])
    if not inventory.add_item(crop_id, amount):
        crop_failed.emit(plot_id, "Inventory is full.")
        return 0
    plots.erase(plot_id)
    crop_harvested.emit(plot_id, crop_id, amount)
    return amount


func get_save_data() -> Dictionary:
    var saved_plots: Dictionary = {}
    for plot_id in plots:
        var plot: Dictionary = plots[plot_id]
        saved_plots[String(plot_id)] = {
            "crop_id": String(plot["crop_id"]),
            "planted_at": float(plot["planted_at"])
        }
    return {
        "next_plot_id": _next_plot_id,
        "plots": saved_plots
    }

func load_save_data(data: Dictionary) -> void:
    plots.clear()
    _next_plot_id = 1
    var saved_plots: Dictionary = data.get("plots", {})
    for key in saved_plots:
        var plot_id := int(key)
        var saved_plot: Dictionary = saved_plots[key]
        var crop_id := StringName(saved_plot.get("crop_id", ""))
        if plot_id <= 0 or not CROPS.has(crop_id):
            continue
        var planted_at := float(saved_plot.get("planted_at", Time.get_unix_time_from_system()))
        plots[plot_id] = {
            "crop_id": crop_id,
            "planted_at": planted_at,
            "ready": false
        }
        crop_planted.emit(plot_id, crop_id)
        _next_plot_id = maxi(_next_plot_id, plot_id + 1)
    _next_plot_id = maxi(_next_plot_id, int(data.get("next_plot_id", 1)))
