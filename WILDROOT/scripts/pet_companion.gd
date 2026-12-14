extends CharacterBody3D
class_name WildrootPetCompanion

signal pet_tamed(pet_id: StringName)
signal pet_taming_failed(pet_id: StringName, reason: String)

## Attach to a future animal scene. Taming is peaceful: offer its preferred food.
@export var pet_id: StringName = &"forest_wolf"
@export var display_name: String = "Forest Wolf"
@export var preferred_food: StringName = &"raw_meat"
@export_range(1, 20) var food_required: int = 3
@export var follow_speed: float = 3.0
@export var follow_distance: float = 2.5

var is_tamed: bool = false
var pet_owner: Node3D

func offer_food(inventory: WildrootInventory, player: Node3D) -> bool:
    if is_tamed:
        pet_taming_failed.emit(pet_id, "This companion already has an owner.")
        return false
    if not is_instance_valid(inventory) or not is_instance_valid(player):
        pet_taming_failed.emit(pet_id, "Missing inventory or player reference.")
        return false
    if not inventory.has_item(preferred_food, food_required):
        pet_taming_failed.emit(pet_id, "This animal needs more of its preferred food.")
        return false
    if not inventory.remove_item(preferred_food, food_required):
        pet_taming_failed.emit(pet_id, "Food could not be used.")
        return false
    pet_owner = player
    is_tamed = true
    pet_tamed.emit(pet_id)
    return true

func _physics_process(delta: float) -> void:
    if not is_tamed or not is_instance_valid(pet_owner):
        velocity.x = move_toward(velocity.x, 0.0, follow_speed * delta)
        velocity.z = move_toward(velocity.z, 0.0, follow_speed * delta)
        if not is_on_floor():
            velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
        move_and_slide()
        return

    var offset := pet_owner.global_position - global_position
    offset.y = 0.0
    if offset.length() > follow_distance:
        var direction := offset.normalized()
        velocity.x = direction.x * follow_speed
        velocity.z = direction.z * follow_speed
        rotation.y = atan2(-direction.x, -direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0.0, follow_speed * delta)
        velocity.z = move_toward(velocity.z, 0.0, follow_speed * delta)

    if not is_on_floor():
        velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
    move_and_slide()
