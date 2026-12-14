extends CanvasLayer
## Lightweight survival HUD. Reads the Player/SurvivalStats node in the main scene.

@onready var health_bar: ProgressBar = $MarginContainer/Panel/VBox/Health
@onready var hunger_bar: ProgressBar = $MarginContainer/Panel/VBox/Hunger
@onready var thirst_bar: ProgressBar = $MarginContainer/Panel/VBox/Thirst
@onready var stamina_bar: ProgressBar = $MarginContainer/Panel/VBox/Stamina
@onready var status_label: Label = $MarginContainer/Panel/VBox/Status

var stats: WildrootSurvivalStats
var inventory: WildrootInventory
@onready var resources_label: Label = $MarginContainer/Panel/VBox/Resources

func _ready() -> void:
    var player := get_node_or_null("/root/WILDROOT/Player")
    if player:
        stats = player.get_node_or_null("SurvivalStats") as WildrootSurvivalStats
        inventory = player.get_node_or_null("Inventory") as WildrootInventory
    if stats == null:
        status_label.text = "HUD: player stats not found"
        push_warning("WILDROOT HUD could not find Player/SurvivalStats.")
    else:
        status_label.text = "SURVIVAL STATUS"

func _process(_delta: float) -> void:
    if not is_instance_valid(stats):
        return
    health_bar.value = stats.health
    hunger_bar.value = stats.hunger
    thirst_bar.value = stats.thirst
    stamina_bar.value = stats.stamina
    if is_instance_valid(inventory):
        resources_label.text = "WOOD: %d   STONE: %d" % [inventory.get_item_count(&"wood"), inventory.get_item_count(&"stone")]
