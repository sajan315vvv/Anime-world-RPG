extends CanvasLayer
## Lightweight survival HUD with inventory and crafting panels.

@onready var health_bar: ProgressBar = $MarginContainer/Panel/VBox/Health
@onready var hunger_bar: ProgressBar = $MarginContainer/Panel/VBox/Hunger
@onready var thirst_bar: ProgressBar = $MarginContainer/Panel/VBox/Thirst
@onready var stamina_bar: ProgressBar = $MarginContainer/Panel/VBox/Stamina
@onready var status_label: Label = $MarginContainer/Panel/VBox/Status
@onready var resources_label: Label = $MarginContainer/Panel/VBox/Resources

var stats: WildrootSurvivalStats
var inventory: WildrootInventory
var crafting_manager: WildrootCraftingManager
var inventory_panel: PanelContainer
var inventory_text: Label
var craft_panel: PanelContainer
var craft_status: Label

const RECIPE_LABELS := {
    &"campfire": "Campfire  |  Wood 5 + Stone 3",
    &"wooden_chest": "Storage Chest  |  Wood 8",
    &"basic_shelter": "Basic Shelter  |  Wood 12 + Fiber 6",
    &"workbench": "Workbench  |  Wood 10 + Stone 4",
    &"stone_axe": "Stone Axe  |  Wood 3 + Stone 5 + Fiber 2",
    &"stone_pickaxe": "Stone Pickaxe  |  Wood 3 + Stone 7 + Fiber 2",
    &"wooden_spear": "Wooden Spear  |  Wood 4 + Fiber 2",
    &"simple_bow": "Simple Bow  |  Wood 5 + Fiber 4",
    &"wooden_wall": "Wood Wall  |  Wood 6",
    &"wooden_floor": "Wood Floor  |  Wood 4",
    &"wooden_door": "Wood Door  |  Wood 5 + Fiber 1",
    &"farm_plot": "Farm Plot  |  Wood 3 + Fiber 4",
    &"wheat_seeds": "Wheat Seeds x3  |  Berry 2",
    &"carrot_seeds": "Carrot Seeds x2  |  Berry 2",
    &"berry_seeds": "Berry Seeds x2  |  Berry 3"
}

func _ready() -> void:
    var player := get_node_or_null("/root/WILDROOT/Player")
    if player:
        stats = player.get_node_or_null("SurvivalStats") as WildrootSurvivalStats
        inventory = player.get_node_or_null("Inventory") as WildrootInventory

    crafting_manager = WildrootCraftingManager.new()
    crafting_manager.name = "CraftingManager"
    add_child(crafting_manager)
    crafting_manager.crafting_succeeded.connect(_on_crafting_succeeded)
    crafting_manager.crafting_failed.connect(_on_crafting_failed)

    if stats == null:
        status_label.text = "HUD: player stats not found"
        push_warning("WILDROOT HUD could not find Player/SurvivalStats.")
    else:
        status_label.text = "SURVIVAL STATUS"

    _build_action_buttons()
    _build_inventory_panel()
    _build_craft_panel()
    if is_instance_valid(inventory):
        inventory.inventory_changed.connect(_refresh_inventory)
    _refresh_inventory()

func _process(_delta: float) -> void:
    if not is_instance_valid(stats):
        return
    health_bar.value = stats.health
    hunger_bar.value = stats.hunger
    thirst_bar.value = stats.thirst
    stamina_bar.value = stats.stamina
    if is_instance_valid(inventory):
        resources_label.text = "WOOD: %d   STONE: %d   BERRY: %d   FIBER: %d" % [
            inventory.get_item_count(&"wood"),
            inventory.get_item_count(&"stone"),
            inventory.get_item_count(&"berry"),
            inventory.get_item_count(&"fiber")
        ]

func _build_action_buttons() -> void:
    var actions := HBoxContainer.new()
    actions.name = "ActionButtons"
    actions.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    actions.position = Vector2(-270.0, 18.0)
    actions.size = Vector2(252.0, 42.0)
    add_child(actions)

    var inventory_button := Button.new()
    inventory_button.text = "INVENTORY"
    inventory_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    inventory_button.pressed.connect(_toggle_inventory)
    actions.add_child(inventory_button)

    var craft_button := Button.new()
    craft_button.text = "CRAFT"
    craft_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    craft_button.pressed.connect(_toggle_crafting)
    actions.add_child(craft_button)

func _build_inventory_panel() -> void:
    inventory_panel = PanelContainer.new()
    inventory_panel.name = "InventoryPanel"
    inventory_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    inventory_panel.position = Vector2(-270.0, 68.0)
    inventory_panel.size = Vector2(252.0, 260.0)
    inventory_panel.visible = false
    add_child(inventory_panel)

    var box := VBoxContainer.new()
    inventory_panel.add_child(box)
    var title := Label.new()
    title.text = "INVENTORY  (24 SLOTS)"
    box.add_child(title)
    inventory_text = Label.new()
    inventory_text.text = "No items yet"
    inventory_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    box.add_child(inventory_text)
    var close_button := Button.new()
    close_button.text = "CLOSE"
    close_button.pressed.connect(func(): inventory_panel.visible = false)
    box.add_child(close_button)

func _build_craft_panel() -> void:
    craft_panel = PanelContainer.new()
    craft_panel.name = "CraftingPanel"
    craft_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    craft_panel.position = Vector2(-310.0, 68.0)
    craft_panel.size = Vector2(292.0, 440.0)
    craft_panel.visible = false
    add_child(craft_panel)

    var box := VBoxContainer.new()
    craft_panel.add_child(box)
    var title := Label.new()
    title.text = "CRAFTING"
    box.add_child(title)
    craft_status = Label.new()
    craft_status.text = "Choose a recipe"
    craft_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    box.add_child(craft_status)

    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    box.add_child(scroll)
    var recipe_list := VBoxContainer.new()
    recipe_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.add_child(recipe_list)

    for recipe_id in crafting_manager.get_recipe_list():
        var recipe_button := Button.new()
        recipe_button.text = String(RECIPE_LABELS.get(recipe_id, recipe_id))
        recipe_button.custom_minimum_size.y = 42.0
        recipe_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        recipe_button.pressed.connect(_craft_recipe.bind(recipe_id))
        recipe_list.add_child(recipe_button)

    var close_button := Button.new()
    close_button.text = "CLOSE"
    close_button.pressed.connect(func(): craft_panel.visible = false)
    box.add_child(close_button)

func _toggle_inventory() -> void:
    inventory_panel.visible = not inventory_panel.visible
    if inventory_panel.visible:
        craft_panel.visible = false
        _refresh_inventory()

func _toggle_crafting() -> void:
    craft_panel.visible = not craft_panel.visible
    if craft_panel.visible:
        inventory_panel.visible = false

func _refresh_inventory() -> void:
    if not is_instance_valid(inventory_text):
        return
    if not is_instance_valid(inventory) or inventory.items.is_empty():
        inventory_text.text = "No items yet"
        return
    var lines: PackedStringArray = []
    for item_id in inventory.items:
        lines.append("%s  x%d" % [String(item_id).replace("_", " ").capitalize(), int(inventory.items[item_id])])
    inventory_text.text = "\n".join(lines) + "\n\nSlots: %d / %d" % [
        inventory.get_used_slots(), inventory.slot_limit
    ]

func _craft_recipe(recipe_id: StringName) -> void:
    if not is_instance_valid(inventory):
        craft_status.text = "Inventory unavailable."
        return
    crafting_manager.craft(recipe_id, inventory)

func _on_crafting_succeeded(recipe_id: StringName) -> void:
    craft_status.text = "Made: %s" % String(RECIPE_LABELS.get(recipe_id, recipe_id))
    _refresh_inventory()

func _on_crafting_failed(_recipe_id: StringName, reason: String) -> void:
    craft_status.text = reason
