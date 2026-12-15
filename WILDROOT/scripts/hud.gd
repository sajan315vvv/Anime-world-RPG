extends CanvasLayer
## Lightweight survival HUD with inventory and crafting panels.

const FARM_PLOT_SCENE := preload("res://scenes/farm_plot.tscn")

@onready var health_bar: ProgressBar = $MarginContainer/Panel/VBox/Health
@onready var hunger_bar: ProgressBar = $MarginContainer/Panel/VBox/Hunger
@onready var thirst_bar: ProgressBar = $MarginContainer/Panel/VBox/Thirst
@onready var stamina_bar: ProgressBar = $MarginContainer/Panel/VBox/Stamina
@onready var status_label: Label = $MarginContainer/Panel/VBox/Status
@onready var resources_label: Label = $MarginContainer/Panel/VBox/Resources

var stats: WildrootSurvivalStats
var inventory: WildrootInventory
var crafting_manager: WildrootCraftingManager
var farming_manager: WildrootFarmingManager
var farm_panel: PanelContainer
var farm_status: Label
var farm_plot_list: VBoxContainer
var inventory_panel: PanelContainer
var inventory_text: Label
var craft_panel: PanelContainer
var craft_status: Label
var cooking_manager: WildrootCookingManager
var cooking_panel: PanelContainer
var cooking_status: Label
var save_manager: WildrootSaveManager
var save_status: Label
var pet_panel: PanelContainer
var building_manager: WildrootBuildingManager
var build_panel: PanelContainer
var build_status: Label
var storage_panel: PanelContainer
var storage_status: Label
var storage_inventory_list: VBoxContainer
var storage_chest_list: VBoxContainer
var active_chest: StaticBody3D
var _storage_refresh_elapsed: float = 0.0
var pet_list: VBoxContainer
var _pet_refresh_elapsed: float = 0.0
var _farm_refresh_elapsed: float = 0.0
var _farm_visuals: Dictionary = {}
var interaction_prompt: Label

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
    &"wooden_window": "Wood Window Frame  |  Wood 7 + Fiber 2",
    &"wooden_corner_post": "Wood Corner Post  |  Wood 3",
    &"wooden_floor": "Wood Floor  |  Wood 4",
    &"wooden_door": "Wood Door  |  Wood 5 + Fiber 1",
    &"wooden_roof": "Wood Roof  |  Wood 8 + Fiber 2",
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
        if player.has_signal("interaction_feedback"):
            player.connect("interaction_feedback", Callable(self, "_on_player_interaction_feedback"))
        if player.has_signal("interaction_hint_changed"):
            player.connect("interaction_hint_changed", Callable(self, "_on_interaction_hint_changed"))

    crafting_manager = WildrootCraftingManager.new()
    crafting_manager.name = "CraftingManager"
    add_child(crafting_manager)
    crafting_manager.crafting_succeeded.connect(_on_crafting_succeeded)
    crafting_manager.crafting_failed.connect(_on_crafting_failed)
    farming_manager = WildrootFarmingManager.new()
    farming_manager.name = "FarmingManager"
    add_child(farming_manager)
    farming_manager.crop_planted.connect(_on_crop_planted)
    farming_manager.crop_harvested.connect(_on_crop_harvested)
    farming_manager.crop_failed.connect(_on_crop_failed)

    if stats == null:
        status_label.text = "HUD: player stats not found"
        push_warning("WILDROOT HUD could not find Player/SurvivalStats.")
    else:
        status_label.text = "SURVIVAL STATUS"

    save_manager = WildrootSaveManager.new()
    save_manager.name = "SaveManager"
    add_child(save_manager)
    save_manager.save_completed.connect(_on_save_completed)
    save_manager.save_failed.connect(_on_save_failed)
    save_manager.load_failed.connect(_on_load_failed)
    _build_interaction_prompt()
    _build_save_controls()
    _build_action_buttons()
    _build_inventory_panel()
    _build_craft_panel()
    cooking_manager = WildrootCookingManager.new()
    cooking_manager.name = "CookingManager"
    add_child(cooking_manager)
    cooking_manager.cooking_succeeded.connect(_on_cooking_succeeded)
    cooking_manager.cooking_failed.connect(_on_cooking_failed)
    cooking_manager.food_eaten.connect(_on_food_eaten)
    _build_cooking_panel()
    _build_farm_panel()
    _build_pet_panel()
    building_manager = WildrootBuildingManager.new()
    building_manager.name = "BuildingManager"
    add_child(building_manager)
    building_manager.piece_placed.connect(_on_build_piece_placed)
    building_manager.storage_changed.connect(_refresh_storage_panel)
    building_manager.placement_failed.connect(_on_build_placement_failed)
    _build_build_panel()
    _connect_resource_feedback()
    if is_instance_valid(inventory):
        inventory.inventory_changed.connect(_refresh_inventory)
    _refresh_inventory()

func _process(delta: float) -> void:
    if is_instance_valid(farm_panel) and farm_panel.visible:
        _farm_refresh_elapsed += delta
        if _farm_refresh_elapsed >= 1.0:
            _farm_refresh_elapsed = 0.0
            _refresh_farm_plots()
    if is_instance_valid(pet_panel) and pet_panel.visible:
        _pet_refresh_elapsed += delta
        if _pet_refresh_elapsed >= 1.0:
            _pet_refresh_elapsed = 0.0
            _refresh_pet_roster()
    if is_instance_valid(storage_panel) and storage_panel.visible:
        _storage_refresh_elapsed += delta
        if _storage_refresh_elapsed >= 1.0:
            _storage_refresh_elapsed = 0.0
            _refresh_storage_panel()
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


func _build_save_controls() -> void:
    var bar := HBoxContainer.new()
    bar.name = "SaveControls"
    bar.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    bar.position = Vector2(18.0, -58.0)
    bar.size = Vector2(310.0, 40.0)
    add_child(bar)

    var save_button := Button.new()
    save_button.text = "SAVE"
    save_button.custom_minimum_size.x = 90.0
    save_button.pressed.connect(_save_game)
    bar.add_child(save_button)

    var load_button := Button.new()
    load_button.text = "LOAD"
    load_button.custom_minimum_size.x = 90.0
    load_button.pressed.connect(_load_game)
    bar.add_child(load_button)

    save_status = Label.new()
    save_status.text = "Not saved"
    save_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    save_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    bar.add_child(save_status)

func _save_game() -> void:
    if not is_instance_valid(save_manager) or not is_instance_valid(stats) or not is_instance_valid(inventory):
        if is_instance_valid(save_status):
            save_status.text = "Save unavailable"
        return
    var player := get_node_or_null("/root/WILDROOT/Player") as Node3D
    save_manager.save_game(stats, inventory, player, farming_manager, building_manager)

func _load_game() -> void:
    if not is_instance_valid(save_manager) or not is_instance_valid(stats) or not is_instance_valid(inventory):
        if is_instance_valid(save_status):
            save_status.text = "Load unavailable"
        return
    var data := save_manager.load_game()
    if data.is_empty():
        return
    for visual in _farm_visuals.values():
        if is_instance_valid(visual):
            (visual as Node).queue_free()
    _farm_visuals.clear()
    var player := get_node_or_null("/root/WILDROOT/Player") as Node3D
    if save_manager.apply_save(data, stats, inventory, player, farming_manager, building_manager):
        _refresh_inventory()
        _refresh_farm_plots()
        save_status.text = "Loaded"

func _on_save_completed() -> void:
    save_status.text = "Saved"

func _on_save_failed(reason: String) -> void:
    save_status.text = reason

func _on_load_failed(reason: String) -> void:
    save_status.text = reason


func _dismantle_nearest_building() -> void:
    var player := get_node_or_null("/root/WILDROOT/Player") as Node3D
    if not is_instance_valid(building_manager):
        build_status.text = "Building system unavailable."
        return
    if building_manager.dismantle_nearest_piece(player, inventory, 4.0):
        build_status.text = "Nearest building piece dismantled. Partial materials returned."
        _refresh_inventory()
    else:
        build_status.text = "Cannot dismantle: check distance, chest contents and inventory space."

func _open_nearby_chest() -> void:
    var player := get_node_or_null("/root/WILDROOT/Player") as Node3D
    active_chest = building_manager.get_nearest_chest(player, 4.0) if is_instance_valid(building_manager) else null
    if not is_instance_valid(active_chest):
        build_status.text = "No chest nearby. Stand close to a placed chest."
        return
    if not is_instance_valid(storage_panel):
        _build_storage_panel()
    storage_panel.visible = true
    build_panel.visible = false
    _refresh_storage_panel()

func _build_storage_panel() -> void:
    storage_panel = PanelContainer.new()
    storage_panel.name = "StoragePanel"
    storage_panel.set_anchors_preset(Control.PRESET_CENTER)
    storage_panel.position = Vector2(-170.0, -220.0)
    storage_panel.size = Vector2(340.0, 440.0)
    add_child(storage_panel)
    var box := VBoxContainer.new()
    storage_panel.add_child(box)
    var title := Label.new()
    title.text = "STORAGE CHEST"
    box.add_child(title)
    storage_status = Label.new()
    storage_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    box.add_child(storage_status)
    var inventory_title := Label.new()
    inventory_title.text = "YOUR ITEMS — tap to store 1"
    box.add_child(inventory_title)
    storage_inventory_list = VBoxContainer.new()
    box.add_child(storage_inventory_list)
    var chest_title := Label.new()
    chest_title.text = "CHEST ITEMS — tap to take 1"
    box.add_child(chest_title)
    storage_chest_list = VBoxContainer.new()
    box.add_child(storage_chest_list)
    var close := Button.new()
    close.text = "CLOSE"
    close.pressed.connect(func():
        storage_panel.visible = false
        active_chest = null
    )
    box.add_child(close)

func _refresh_storage_panel() -> void:
    if not is_instance_valid(storage_panel) or not storage_panel.visible:
        return
    if not is_instance_valid(active_chest):
        storage_status.text = "Chest is no longer available."
        storage_panel.visible = false
        return
    for child in storage_inventory_list.get_children():
        child.queue_free()
    for child in storage_chest_list.get_children():
        child.queue_free()
    var player := get_node_or_null("/root/WILDROOT/Player") as Node3D
    if not is_instance_valid(player) or player.global_position.distance_to(active_chest.global_position) > 5.0:
        storage_status.text = "Move closer to the chest."
        return
    storage_status.text = "Nearby chest ready. Each tap moves 1 item."
    for item_id in inventory.items:
        var amount := int(inventory.items[item_id])
        var button := Button.new()
        button.text = "Store %s  x%d" % [String(item_id).replace("_", " ").capitalize(), amount]
        button.pressed.connect(_store_chest_item.bind(StringName(item_id)))
        storage_inventory_list.add_child(button)
    var stored := building_manager.get_chest_items(active_chest)
    if stored.is_empty():
        var empty := Label.new()
        empty.text = "Chest is empty."
        storage_chest_list.add_child(empty)
    else:
        for item_key in stored:
            var button := Button.new()
            button.text = "Take %s  x%d" % [String(item_key).replace("_", " ").capitalize(), int(stored[item_key])]
            button.pressed.connect(_take_chest_item.bind(StringName(item_key)))
            storage_chest_list.add_child(button)

func _store_chest_item(item_id: StringName) -> void:
    if building_manager.store_item(active_chest, inventory, item_id, 1):
        _refresh_inventory()
        _refresh_storage_panel()
    else:
        storage_status.text = "Could not store item. Check chest space and inventory."

func _take_chest_item(item_id: StringName) -> void:
    if building_manager.take_item(active_chest, inventory, item_id, 1):
        _refresh_inventory()
        _refresh_storage_panel()
    else:
        storage_status.text = "Could not take item. Your inventory may be full."

func _build_action_buttons() -> void:
    var actions := HBoxContainer.new()
    actions.name = "ActionButtons"
    actions.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    actions.position = Vector2(-430.0, 18.0)
    actions.size = Vector2(412.0, 42.0)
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

    var farm_button := Button.new()
    farm_button.text = "FARM"
    farm_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    farm_button.pressed.connect(_toggle_farming)
    actions.add_child(farm_button)

    var cooking_button := Button.new()
    cooking_button.text = "COOK"
    cooking_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    cooking_button.pressed.connect(_toggle_cooking)
    actions.add_child(cooking_button)

    var build_button := Button.new()
    build_button.text = "BUILD"
    build_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    build_button.pressed.connect(_toggle_building)
    actions.add_child(build_button)

    var pets_button := Button.new()
    pets_button.text = "PETS"
    pets_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    pets_button.pressed.connect(_toggle_pets)
    actions.add_child(pets_button)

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
        farm_panel.visible = false
        cooking_panel.visible = false
        pet_panel.visible = false
        build_panel.visible = false
        _refresh_inventory()

func _toggle_crafting() -> void:
    craft_panel.visible = not craft_panel.visible
    if craft_panel.visible:
        inventory_panel.visible = false
        farm_panel.visible = false
        cooking_panel.visible = false
        pet_panel.visible = false
        build_panel.visible = false

func _build_cooking_panel() -> void:
    cooking_panel = PanelContainer.new()
    cooking_panel.name = "CookingPanel"
    cooking_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    cooking_panel.position = Vector2(-310.0, 68.0)
    cooking_panel.size = Vector2(292.0, 300.0)
    cooking_panel.visible = false
    add_child(cooking_panel)

    var box := VBoxContainer.new()
    cooking_panel.add_child(box)
    var title := Label.new()
    title.text = "COOKING"
    box.add_child(title)
    cooking_status = Label.new()
    cooking_status.text = "Carry a crafted Campfire to cook."
    cooking_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    box.add_child(cooking_status)

    var berry_button := Button.new()
    berry_button.text = "Cook Berry Snack  |  Berry 2 + Wood 1"
    berry_button.pressed.connect(_cook_recipe.bind(&"berry_bake"))
    box.add_child(berry_button)
    var carrot_button := Button.new()
    carrot_button.text = "Roast Carrots  |  Carrot 2 + Wood 1"
    carrot_button.pressed.connect(_cook_recipe.bind(&"roasted_carrot"))
    box.add_child(carrot_button)
    var porridge_button := Button.new()
    porridge_button.text = "Make Trail Porridge  |  Wheat 1 + Berry 1"
    porridge_button.pressed.connect(_cook_recipe.bind(&"trail_porridge"))
    box.add_child(porridge_button)

    var eat_button := Button.new()
    eat_button.text = "Eat Best Available Meal"
    eat_button.pressed.connect(_eat_best_food)
    box.add_child(eat_button)
    var close_button := Button.new()
    close_button.text = "CLOSE"
    close_button.pressed.connect(func(): cooking_panel.visible = false)
    box.add_child(close_button)

func _toggle_cooking() -> void:
    cooking_panel.visible = not cooking_panel.visible
    if cooking_panel.visible:
        inventory_panel.visible = false
        craft_panel.visible = false
        farm_panel.visible = false
        pet_panel.visible = false
        build_panel.visible = false

func _cook_recipe(recipe_id: StringName) -> void:
    if not is_instance_valid(inventory):
        cooking_status.text = "Inventory unavailable."
        return
    cooking_manager.cook(recipe_id, inventory)

func _eat_best_food() -> void:
    if not is_instance_valid(inventory) or not is_instance_valid(stats):
        cooking_status.text = "Player stats or inventory unavailable."
        return
    var food_order: Array[StringName] = [&"trail_porridge", &"roasted_carrots", &"cooked_berries"]
    for food_id in food_order:
        if inventory.has_item(food_id, 1):
            cooking_manager.eat(food_id, inventory, stats)
            return
    cooking_status.text = "No cooked food available."

func _on_cooking_succeeded(food_id: StringName) -> void:
    cooking_status.text = "Prepared: %s" % String(food_id).replace("_", " ").capitalize()
    _refresh_inventory()

func _on_cooking_failed(_recipe_id: StringName, reason: String) -> void:
    cooking_status.text = reason

func _on_food_eaten(food_id: StringName, hunger_restored: float) -> void:
    cooking_status.text = "Ate %s (+%d hunger)." % [String(food_id).replace("_", " "), int(hunger_restored)]
    _refresh_inventory()

func _build_farm_panel() -> void:
    farm_panel = PanelContainer.new()
    farm_panel.name = "FarmingPanel"
    farm_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    farm_panel.position = Vector2(-310.0, 68.0)
    farm_panel.size = Vector2(292.0, 330.0)
    farm_panel.visible = false
    add_child(farm_panel)

    var box := VBoxContainer.new()
    farm_panel.add_child(box)
    var title := Label.new()
    title.text = "FARMING"
    box.add_child(title)
    farm_status = Label.new()
    farm_status.text = "Plant seeds, then harvest when ready."
    farm_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    box.add_child(farm_status)

    var wheat_button := Button.new()
    wheat_button.text = "Plant Wheat  |  1 seed"
    wheat_button.pressed.connect(_plant_crop.bind(&"wheat"))
    box.add_child(wheat_button)
    var carrot_button := Button.new()
    carrot_button.text = "Plant Carrot  |  1 seed"
    carrot_button.pressed.connect(_plant_crop.bind(&"carrot"))
    box.add_child(carrot_button)
    var berry_button := Button.new()
    berry_button.text = "Plant Berry Bush  |  1 seed"
    berry_button.pressed.connect(_plant_crop.bind(&"berry_bush"))
    box.add_child(berry_button)

    farm_plot_list = VBoxContainer.new()
    farm_plot_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
    box.add_child(farm_plot_list)
    var close_button := Button.new()
    close_button.text = "CLOSE"
    close_button.pressed.connect(func(): farm_panel.visible = false)
    box.add_child(close_button)

func _toggle_farming() -> void:
    farm_panel.visible = not farm_panel.visible
    if farm_panel.visible:
        inventory_panel.visible = false
        craft_panel.visible = false
        cooking_panel.visible = false
        pet_panel.visible = false
        build_panel.visible = false
        _refresh_farm_plots()

func _plant_crop(crop_id: StringName) -> void:
    if not is_instance_valid(inventory):
        farm_status.text = "Inventory unavailable."
        return
    var plot_id := farming_manager.plant_crop(inventory, crop_id)
    if plot_id > 0:
        _refresh_farm_plots()

func _refresh_farm_plots() -> void:
    if not is_instance_valid(farm_plot_list):
        return
    for child in farm_plot_list.get_children():
        child.queue_free()
    for plot_id in farming_manager.plots:
        var crop_id: StringName = farming_manager.plots[plot_id]["crop_id"]
        var ready := farming_manager.is_ready(int(plot_id))
        var row := HBoxContainer.new()
        var label := Label.new()
        label.text = "%s #%d — %s" % [
            String(crop_id).replace("_", " ").capitalize(),
            int(plot_id),
            "READY" if ready else "GROWING"
        ]
        label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row.add_child(label)
        var harvest_button := Button.new()
        harvest_button.text = "HARVEST" if ready else "WAIT"
        harvest_button.disabled = not ready
        harvest_button.pressed.connect(_harvest_crop.bind(int(plot_id)))
        row.add_child(harvest_button)
        farm_plot_list.add_child(row)

func _harvest_crop(plot_id: int) -> void:
    var amount := farming_manager.harvest_crop(inventory, plot_id)
    if amount > 0:
        _refresh_farm_plots()

func _on_crop_planted(plot_id: int, crop_id: StringName) -> void:
    farm_status.text = "Planted %s in plot #%d." % [String(crop_id), plot_id]
    var world := get_node_or_null("/root/WILDROOT")
    var player := get_node_or_null("/root/WILDROOT/Player") as Node3D
    if not is_instance_valid(world) or not is_instance_valid(player):
        return
    var visual := FARM_PLOT_SCENE.instantiate() as WildrootFarmPlotVisual
    var crop_data: Dictionary = WildrootFarmingManager.CROPS[crop_id]
    visual.configure_plot(crop_id, Time.get_unix_time_from_system(), float(crop_data["grow_seconds"]))
    world.add_child(visual)
    var grid_index := plot_id - 1
    var column := grid_index % 3
    var row := int(grid_index / 3)
    var side_offset := (float(column) - 1.0) * 1.8
    var forward_offset := 3.0 + float(row) * 1.8
    visual.global_position = player.global_position + player.global_basis.x * side_offset - player.global_basis.z * forward_offset
    _farm_visuals[plot_id] = visual

func _on_crop_harvested(plot_id: int, crop_id: StringName, amount: int) -> void:
    farm_status.text = "Harvested %d %s." % [amount, String(crop_id)]
    if _farm_visuals.has(plot_id):
        var visual: Node = _farm_visuals[plot_id]
        if is_instance_valid(visual):
            visual.queue_free()
        _farm_visuals.erase(plot_id)

func _on_crop_failed(_plot_id: int, reason: String) -> void:
    farm_status.text = reason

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

func _connect_resource_feedback() -> void:
    for node in get_tree().get_nodes_in_group("wildroot_resources"):
        if not node is WildrootResourceNode:
            continue
        var resource := node as WildrootResourceNode
        if not resource.resource_harvested.is_connected(_on_resource_harvested):
            resource.resource_harvested.connect(_on_resource_harvested)
        if not resource.resource_depleted.is_connected(_on_resource_depleted):
            resource.resource_depleted.connect(_on_resource_depleted)
        if not resource.resource_respawned.is_connected(_on_resource_respawned):
            resource.resource_respawned.connect(_on_resource_respawned)
    for node in get_tree().get_nodes_in_group("wildroot_pets"):
        if not node is WildrootPetCompanion:
            continue
        var pet := node as WildrootPetCompanion
        if not pet.pet_tamed.is_connected(_on_pet_tamed):
            pet.pet_tamed.connect(_on_pet_tamed)
        if not pet.pet_taming_failed.is_connected(_on_pet_taming_failed):
            pet.pet_taming_failed.connect(_on_pet_taming_failed)

func _on_pet_tamed(pet_id: StringName) -> void:
    var pet := _find_pet_by_id(pet_id)
    var display := String(pet_id).replace("_", " ").capitalize()
    if is_instance_valid(pet):
        display = pet.display_name
    status_label.text = "%s joined your team!" % display
    _refresh_pet_roster()

func _on_pet_taming_failed(pet_id: StringName, reason: String) -> void:
    var display := String(pet_id).replace("_", " ").capitalize()
    var pet := _find_pet_by_id(pet_id)
    if is_instance_valid(pet):
        display = pet.display_name
    status_label.text = "%s: %s" % [display, reason]

func _find_pet_by_id(pet_id: StringName) -> WildrootPetCompanion:
    for node in get_tree().get_nodes_in_group("wildroot_pets"):
        if node is WildrootPetCompanion and (node as WildrootPetCompanion).pet_id == pet_id:
            return node as WildrootPetCompanion
    return null

func _on_resource_harvested(resource_id: StringName, amount: int, remaining: int) -> void:
    status_label.text = "Collected %d %s  |  %d left" % [
        amount,
        String(resource_id).replace("_", " "),
        remaining
    ]

func _on_resource_depleted(resource_id: StringName) -> void:
    status_label.text = "%s depleted. It may return later." % String(resource_id).replace("_", " ").capitalize()

func _on_resource_respawned(resource_id: StringName) -> void:
    status_label.text = "%s has regrown." % String(resource_id).replace("_", " ").capitalize()

func _build_pet_panel() -> void:
    pet_panel = PanelContainer.new()
    pet_panel.name = "PetRosterPanel"
    pet_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    pet_panel.position = Vector2(-310.0, 68.0)
    pet_panel.size = Vector2(292.0, 300.0)
    pet_panel.visible = false
    add_child(pet_panel)

    var box := VBoxContainer.new()
    pet_panel.add_child(box)
    var title := Label.new()
    title.text = "COMPANION ROSTER"
    box.add_child(title)
    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    box.add_child(scroll)
    pet_list = VBoxContainer.new()
    pet_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.add_child(pet_list)
    var hint := Label.new()
    hint.text = "Approach a wild animal and use INTERACT with its preferred food."
    hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    box.add_child(hint)
    var close_button := Button.new()
    close_button.text = "CLOSE"
    close_button.pressed.connect(func(): pet_panel.visible = false)
    box.add_child(close_button)
    _refresh_pet_roster()

func _toggle_pets() -> void:
    pet_panel.visible = not pet_panel.visible
    if pet_panel.visible:
        inventory_panel.visible = false
        craft_panel.visible = false
        farm_panel.visible = false
        cooking_panel.visible = false
        build_panel.visible = false
        _refresh_pet_roster()

func _refresh_pet_roster() -> void:
    if not is_instance_valid(pet_list):
        return
    for child in pet_list.get_children():
        child.queue_free()
    var pets := get_tree().get_nodes_in_group("wildroot_pets")
    if pets.is_empty():
        var empty_label := Label.new()
        empty_label.text = "No animals found in this region."
        pet_list.add_child(empty_label)
        return
    for node in pets:
        if not node is WildrootPetCompanion:
            continue
        var pet := node as WildrootPetCompanion
        var row := VBoxContainer.new()
        var name_label := Label.new()
        var state := "YOUR COMPANION" if pet.is_tamed else "WILD"
        name_label.text = "%s — %s" % [pet.display_name, state]
        row.add_child(name_label)
        var detail := Label.new()
        if pet.is_tamed:
            var player := get_node_or_null("/root/WILDROOT/Player") as Node3D
            var distance_text := ""
            if is_instance_valid(player):
                distance_text = " • %.0f m away" % pet.global_position.distance_to(player.global_position)
            detail.text = "Following you%s" % distance_text
        else:
            detail.text = "Needs %d %s" % [
                pet.food_required,
                String(pet.preferred_food).replace("_", " ")
            ]
        row.add_child(detail)
        pet_list.add_child(row)


func _build_build_panel() -> void:
    build_panel = PanelContainer.new()
    build_panel.name = "BuildingPanel"
    build_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    build_panel.position = Vector2(-310.0, 68.0)
    build_panel.size = Vector2(292.0, 560.0)
    build_panel.visible = false
    add_child(build_panel)

    var box := VBoxContainer.new()
    build_panel.add_child(box)
    var title := Label.new()
    title.text = "HOME BUILDING"
    box.add_child(title)
    build_status = Label.new()
    build_status.text = "Craft a piece, then place it in front of you."
    build_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    box.add_child(build_status)

    var scroll := ScrollContainer.new()
    scroll.name = "BuildingOptionsScroll"
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.custom_minimum_size.y = 430.0
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    box.add_child(scroll)
    var options_box := VBoxContainer.new()
    options_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.add_child(options_box)

    var pieces := [
        [&"wooden_floor", "Place Wooden Floor"],
        [&"wooden_wall", "Place Wooden Wall"],
        [&"wooden_window", "Place Wooden Window Frame"],
        [&"wooden_corner_post", "Place Wooden Corner Post"],
        [&"wooden_door", "Place Wooden Door"],
        [&"wooden_roof", "Place Wooden Roof"],
        [&"basic_shelter", "Place Basic Shelter"],
        [&"wooden_chest", "Place Storage Chest"]
    ]
    for entry in pieces:
        var piece_button := Button.new()
        piece_button.text = entry[1]
        piece_button.custom_minimum_size.y = 38.0
        piece_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        piece_button.pressed.connect(_place_building_piece.bind(entry[0]))
        options_box.add_child(piece_button)


    var dismantle_button := Button.new()
    dismantle_button.text = "DISMANTLE NEAREST"
    dismantle_button.custom_minimum_size.y = 36.0
    dismantle_button.pressed.connect(_dismantle_nearest_building)
    options_box.add_child(dismantle_button)

    var storage_button := Button.new()
    storage_button.text = "OPEN NEARBY CHEST"
    storage_button.custom_minimum_size.y = 42.0
    storage_button.pressed.connect(_open_nearby_chest)
    options_box.add_child(storage_button)

    var rotate_button := Button.new()
    rotate_button.text = "ROTATE 90°"
    rotate_button.pressed.connect(_rotate_building_preview)
    options_box.add_child(rotate_button)

    var confirm_button := Button.new()
    confirm_button.text = "CONFIRM PLACEMENT"
    confirm_button.custom_minimum_size.y = 42.0
    confirm_button.pressed.connect(_confirm_building_piece)
    options_box.add_child(confirm_button)

    var cancel_button := Button.new()
    cancel_button.text = "CANCEL PREVIEW"
    cancel_button.pressed.connect(_cancel_building_preview)
    options_box.add_child(cancel_button)

    var close_button := Button.new()
    close_button.text = "CLOSE"
    close_button.pressed.connect(func():
        _cancel_building_preview()
        build_panel.visible = false
    )
    options_box.add_child(close_button)

func _toggle_building() -> void:
    build_panel.visible = not build_panel.visible
    if not build_panel.visible:
        _cancel_building_preview()
    if build_panel.visible:
        inventory_panel.visible = false
        craft_panel.visible = false
        farm_panel.visible = false
        cooking_panel.visible = false
        pet_panel.visible = false

func _place_building_piece(item_id: StringName) -> void:
    var player := get_node_or_null("/root/WILDROOT/Player") as Node3D
    if not is_instance_valid(building_manager):
        build_status.text = "Building system unavailable."
        return
    if building_manager.start_preview(item_id, inventory, player):
        build_status.text = "Green = clear place. Red = blocked. Press CONFIRM."

func _rotate_building_preview() -> void:
    if is_instance_valid(building_manager):
        building_manager.rotate_preview_clockwise()

func _confirm_building_piece() -> void:
    if is_instance_valid(building_manager):
        building_manager.confirm_preview()

func _cancel_building_preview() -> void:
    if is_instance_valid(building_manager):
        building_manager.cancel_preview()
    if is_instance_valid(build_status):
        build_status.text = "Preview cancelled. Choose a piece."

func _on_build_piece_placed(item_id: StringName, _position: Vector3) -> void:
    build_status.text = "Placed: %s" % String(item_id).replace("_", " ").capitalize()
    _refresh_inventory()

func _on_build_placement_failed(_item_id: StringName, reason: String) -> void:
    build_status.text = reason


func _on_player_interaction_feedback(message: String) -> void:
    if is_instance_valid(status_label):
        status_label.text = message


func _build_interaction_prompt() -> void:
    interaction_prompt = Label.new()
    interaction_prompt.name = "InteractionPrompt"
    interaction_prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
    interaction_prompt.position = Vector2(-190.0, -112.0)
    interaction_prompt.size = Vector2(380.0, 42.0)
    interaction_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    interaction_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    interaction_prompt.add_theme_font_size_override("font_size", 18)
    interaction_prompt.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
    interaction_prompt.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
    interaction_prompt.add_theme_constant_override("shadow_offset_x", 2)
    interaction_prompt.add_theme_constant_override("shadow_offset_y", 2)
    interaction_prompt.text = ""
    add_child(interaction_prompt)

func _on_interaction_hint_changed(message: String) -> void:
    if is_instance_valid(interaction_prompt):
        interaction_prompt.text = message
