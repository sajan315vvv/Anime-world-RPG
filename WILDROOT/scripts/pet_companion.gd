extends CharacterBody3D
class_name WildrootPetCompanion

signal pet_tamed(pet_id: StringName)
signal pet_taming_failed(pet_id: StringName, reason: String)

## Low-poly placeholder animal. Taming is peaceful: offer its preferred food.
@export var pet_id: StringName = &"forest_wolf"
@export var display_name: String = "Forest Wolf"
@export var preferred_food: StringName = &"raw_meat"
@export_range(1, 20) var food_required: int = 3
@export var follow_speed: float = 3.0
@export var follow_distance: float = 2.5

var is_tamed: bool = false
var pet_owner: Node3D
@export var wild_wander_speed: float = 1.0
@export var wild_wander_radius: float = 4.0
@export var wild_idle_min: float = 2.0
@export var wild_idle_max: float = 5.0
var _wild_home: Vector3
var _wild_target: Vector3
var _wild_wait: float = 0.0

func _ready() -> void:
    add_to_group("wildroot_pets")
    _wild_home = global_position
    _wild_target = global_position
    _wild_wait = randf_range(wild_idle_min, wild_idle_max)
    _create_placeholder_animal()

func get_save_data() -> Dictionary:
    return {
        "pet_id": String(pet_id),
        "is_tamed": is_tamed,
        "position": [global_position.x, global_position.y, global_position.z],
        "rotation_y": rotation.y
    }

func load_save_data(data: Dictionary, player: Node3D) -> void:
    if StringName(data.get("pet_id", "")) != pet_id:
        return
    var saved_position: Array = data.get("position", [])
    if saved_position.size() == 3:
        global_position = Vector3(float(saved_position[0]), float(saved_position[1]), float(saved_position[2]))
    rotation.y = float(data.get("rotation_y", rotation.y))
    is_tamed = bool(data.get("is_tamed", false))
    pet_owner = player if is_tamed and is_instance_valid(player) else null
    _wild_home = global_position
    _wild_target = global_position
    _wild_wait = randf_range(wild_idle_min, wild_idle_max)

func _create_placeholder_animal() -> void:
    var body_color := Color(0.42, 0.44, 0.48)
    if pet_id == &"village_dog":
        body_color = Color(0.58, 0.39, 0.22)
    elif pet_id == &"red_fox":
        body_color = Color(0.82, 0.34, 0.12)
    elif pet_id == &"mountain_dog":
        body_color = Color(0.78, 0.72, 0.60)
    elif pet_id == &"forest_deer":
        body_color = Color(0.48, 0.30, 0.16)
    var fur := StandardMaterial3D.new()
    fur.albedo_color = body_color
    fur.roughness = 0.95
    var dark_fur := StandardMaterial3D.new()
    dark_fur.albedo_color = body_color.darkened(0.28)
    dark_fur.roughness = 0.95
    var collision := CollisionShape3D.new()
    var capsule_shape := CapsuleShape3D.new()
    capsule_shape.radius = 0.45
    capsule_shape.height = 1.6
    collision.shape = capsule_shape
    collision.position.y = 0.8
    add_child(collision)
    var body_mesh := CapsuleMesh.new()
    body_mesh.radius = 0.38
    body_mesh.height = 0.95
    _add_animal_part(body_mesh, fur, Vector3(0.0, 0.58, 0.0), Vector3(1.0, 0.82, 1.35))
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.25
    head_mesh.height = 0.5
    _add_animal_part(head_mesh, fur, Vector3(0.0, 0.94, -0.42), Vector3.ONE)
    var ear_mesh := CylinderMesh.new()
    ear_mesh.top_radius = 0.015
    ear_mesh.bottom_radius = 0.09
    ear_mesh.height = 0.24
    _add_animal_part(ear_mesh, dark_fur, Vector3(-0.15, 1.17, -0.43), Vector3.ONE)
    _add_animal_part(ear_mesh, dark_fur, Vector3(0.15, 1.17, -0.43), Vector3.ONE)
    var leg_mesh := CylinderMesh.new()
    leg_mesh.top_radius = 0.075
    leg_mesh.bottom_radius = 0.09
    leg_mesh.height = 0.38
    for x in [-0.22, 0.22]:
        for z in [-0.28, 0.30]:
            _add_animal_part(leg_mesh, dark_fur, Vector3(x, 0.22, z), Vector3.ONE)
    var tail_mesh := CapsuleMesh.new()
    tail_mesh.radius = 0.075
    tail_mesh.height = 0.42
    _add_animal_part(tail_mesh, dark_fur, Vector3(0.0, 0.64, 0.48), Vector3(0.75, 0.75, 1.0))

func _add_animal_part(mesh: Mesh, material: Material, local_position: Vector3, local_scale: Vector3) -> void:
    var part := MeshInstance3D.new()
    part.mesh = mesh
    part.material_override = material
    part.position = local_position
    part.scale = local_scale
    add_child(part)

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

func _update_wild_behavior(delta: float) -> void:
    var to_target := _wild_target - global_position
    to_target.y = 0.0
    if to_target.length() <= 0.55:
        _wild_wait -= delta
        velocity.x = move_toward(velocity.x, 0.0, wild_wander_speed * delta)
        velocity.z = move_toward(velocity.z, 0.0, wild_wander_speed * delta)
        if _wild_wait <= 0.0:
            var angle := randf() * TAU
            var distance := sqrt(randf()) * wild_wander_radius
            _wild_target = _wild_home + Vector3(cos(angle) * distance, 0.0, sin(angle) * distance)
            _wild_wait = randf_range(wild_idle_min, wild_idle_max)
        return
    var direction := _get_clear_direction(to_target.normalized(), wild_wander_speed)
    if direction == Vector3.ZERO:
        _wild_target = _wild_home + Vector3(
            _rng_range(-wild_wander_radius, wild_wander_radius), 0.0,
            _rng_range(-wild_wander_radius, wild_wander_radius)
        )
        _wild_wait = randf_range(wild_idle_min, wild_idle_max)
        velocity.x = 0.0
        velocity.z = 0.0
        return
    velocity.x = direction.x * wild_wander_speed
    velocity.z = direction.z * wild_wander_speed
    rotation.y = atan2(-direction.x, -direction.z)

func _rng_range(min_value: float, max_value: float) -> float:
    return randf_range(min_value, max_value)

func _get_clear_direction(desired: Vector3, speed: float) -> Vector3:
    var step_distance := maxf(speed * get_physics_process_delta_time() * 4.0, 0.25)
    var candidates := [
        desired,
        desired.rotated(Vector3.UP, deg_to_rad(55.0)),
        desired.rotated(Vector3.UP, deg_to_rad(-55.0)),
        desired.rotated(Vector3.UP, deg_to_rad(110.0)),
        desired.rotated(Vector3.UP, deg_to_rad(-110.0))
    ]
    for candidate: Vector3 in candidates:
        var motion := candidate.normalized() * step_distance
        if not test_move(global_transform, motion):
            return candidate.normalized()
    return Vector3.ZERO

func _physics_process(delta: float) -> void:
    if not is_tamed or not is_instance_valid(pet_owner):
        _update_wild_behavior(delta)
        if not is_on_floor():
            velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
        move_and_slide()
        return
    var offset := pet_owner.global_position - global_position
    offset.y = 0.0
    if offset.length() > follow_distance:
        var direction := _get_clear_direction(offset.normalized(), follow_speed)
        if direction == Vector3.ZERO:
            velocity.x = 0.0
            velocity.z = 0.0
        else:
            velocity.x = direction.x * follow_speed
            velocity.z = direction.z * follow_speed
            rotation.y = atan2(-direction.x, -direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0.0, follow_speed * delta)
        velocity.z = move_toward(velocity.z, 0.0, follow_speed * delta)
    if not is_on_floor():
        velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
    move_and_slide()
