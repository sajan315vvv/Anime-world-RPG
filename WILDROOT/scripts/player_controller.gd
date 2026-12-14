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

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var run_requested: bool = false
var movement_enabled: bool = true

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

    var basis_source: Node3D = camera_pivot if is_instance_valid(camera_pivot) else self
    var forward := -basis_source.global_basis.z
    var right := basis_source.global_basis.x
    forward.y = 0.0
    right.y = 0.0
    forward = forward.normalized()
    right = right.normalized()

    var move_direction := (right * input_vector.x + forward * -input_vector.y).normalized()
    var sprint_active := run_requested or Input.is_action_pressed("sprint")
    var target_speed := run_speed if sprint_active else walk_speed
    var target_velocity := move_direction * target_speed

    velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
    velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

    if move_direction.length_squared() > 0.001:
        var target_angle := atan2(move_direction.x, move_direction.z)
        rotation.y = lerp_angle(rotation.y, target_angle, rotation_speed * delta)

    move_and_slide()

func set_running(enabled: bool) -> void:
    run_requested = enabled

func set_movement_enabled(enabled: bool) -> void:
    movement_enabled = enabled
