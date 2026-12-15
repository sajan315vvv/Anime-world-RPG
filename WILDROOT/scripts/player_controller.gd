extends CharacterBody3D
class_name WildrootPlayerController

## Starter controller for Godot 4. Attach to a CharacterBody3D.
## Required Input Map actions are configured in project.godot.
## Camera pivot is optional; touch controls can call set_running().

@export_group("Movement")
@export var walk_speed: float = 4.5
@export var run_speed: float = 7.0
@export var jump_velocity: float = 4.5
@export var acceleration: float = 14.0
@export var rotation_speed: float = 10.0

@export_group("References")
@export var camera_pivot: Node3D
@export var camera: Camera3D

signal interaction_feedback(message: String)
signal interaction_hint_changed(message: String)

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var run_requested: bool = false
var movement_enabled: bool = true
var inventory: WildrootInventory
var _hint_refresh_timer: float = 0.0
var _last_interaction_hint: String = ""

func _ready() -> void:
    if not is_instance_valid(camera_pivot):
        camera_pivot = get_node_or_null("CameraPivot") as Node3D
    if not is_instance_valid(camera) and is_instance_valid(camera_pivot):
        camera = camera_pivot.get_node_or_null("Camera3D") as Camera3D
    inventory = get_node_or_null("Inventory") as WildrootInventory

func _physics_process(delta: float) -> void:
    if not movement_enabled:
        velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
        if not is_on_floor():
            velocity.y -= gravity * delta
        move_and_slide()
        return

    if not is_on_floor():
        velocity.y -= gravity * delta

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_velocity

    var input_vector := Input.get_vector(
        "move_left", "move_right", "move_forward", "move_back"
    )

    # World-aligned movement keeps controls predictable until a free-look camera is added.
    var forward := Vector3.FORWARD
    var right := Vector3.RIGHT
    if is_instance_valid(camera):
        forward = -camera.global_basis.z
        forward.y = 0.0
        forward = forward.normalized()
        right = camera.global_basis.x
        right.y = 0.0
        right = right.normalized()

    var move_direction := (right * input_vector.x + forward * -input_vector.y).normalized()
    var sprint_active := run_requested or Input.is_action_pressed("sprint")
    var target_speed := run_speed if sprint_active else walk_speed
    var target_velocity := move_direction * target_speed

    velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
    velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

    if move_direction.length_squared() > 0.001:
        var target_angle := atan2(-move_direction.x, -move_direction.z)
        rotation.y = lerp_angle(rotation.y, target_angle, rotation_speed * delta)

    move_and_slide()

    _hint_refresh_timer -= delta
    if _hint_refresh_timer <= 0.0:
        _hint_refresh_timer = 0.15
        _update_interaction_hint()

    if Input.is_action_just_pressed("interact"):
        _try_interact()

func _get_interaction_target() -> Object:
    if not is_instance_valid(camera):
        return null
    var ray_start := camera.global_position
    var ray_direction := -camera.global_basis.z
    if ray_direction.length_squared() < 0.001:
        ray_direction = -global_basis.z
    ray_direction = ray_direction.normalized()
    var query := PhysicsRayQueryParameters3D.create(ray_start, ray_start + ray_direction * 5.0)
    query.exclude = [get_rid()]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    return hit.get("collider") if not hit.is_empty() else null

func _update_interaction_hint() -> void:
    var target := _get_interaction_target()
    var hint := ""
    if target is WildrootResourceNode:
        var resource := target as WildrootResourceNode
        hint = "TAP INTERACT  •  Collect %s" % String(resource.resource_id).replace("_", " ").capitalize()
    elif target is WildrootPetCompanion:
        var pet := target as WildrootPetCompanion
        if pet.is_tamed:
            hint = "%s  •  Your companion" % pet.display_name
        else:
            hint = "TAP INTERACT  •  Tame %s (%d %s)" % [
                pet.display_name, pet.food_required, String(pet.preferred_food).replace("_", " ")
            ]
    if hint != _last_interaction_hint:
        _last_interaction_hint = hint
        interaction_hint_changed.emit(hint)

func _try_interact() -> void:
    if not is_instance_valid(camera) or not is_instance_valid(inventory):
        return
    # Use the same camera-centred target as the on-screen interaction hint.
    var target: Object = _get_interaction_target()
    if target == null:
        return
    if target is WildrootResourceNode:
        var collected := (target as WildrootResourceNode).harvest(inventory)
        if collected > 0:
            interaction_feedback.emit("Collected %d %s." % [collected, String((target as WildrootResourceNode).resource_id).replace("_", " ")])
        else:
            interaction_feedback.emit("Cannot collect: check inventory, resource, or required tool.")
    elif target is WildrootPetCompanion:
        var pet := target as WildrootPetCompanion
        if pet.offer_food(inventory, self):
            interaction_feedback.emit("%s is now your companion!" % pet.display_name)
        else:
            interaction_feedback.emit("Offer %d %s to tame %s." % [
                pet.food_required, String(pet.preferred_food).replace("_", " "), pet.display_name
            ])

func set_running(enabled: bool) -> void:
    run_requested = enabled

func set_movement_enabled(enabled: bool) -> void:
    movement_enabled = enabled
