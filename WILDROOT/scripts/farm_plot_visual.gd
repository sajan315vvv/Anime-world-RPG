extends Node3D
class_name WildrootFarmPlotVisual

@export var crop_id: StringName = &"wheat"
@export var planted_at: float = 0.0
@export var grow_seconds: float = 180.0

var _plant_parts: Array[MeshInstance3D] = []
var _last_stage: int = -1

func _ready() -> void:
    _create_soil()
    _create_crop_parts()
    _update_growth_stage()

func _process(_delta: float) -> void:
    _update_growth_stage()

func configure_plot(new_crop_id: StringName, new_planted_at: float, new_grow_seconds: float) -> void:
    crop_id = new_crop_id
    planted_at = new_planted_at
    grow_seconds = maxf(1.0, new_grow_seconds)
    if is_node_ready():
        _update_growth_stage(true)

func _create_soil() -> void:
    var soil := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(1.35, 0.12, 1.35)
    soil.mesh = mesh
    soil.position.y = 0.0
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.28, 0.17, 0.10)
    material.roughness = 1.0
    soil.material_override = material
    add_child(soil)

func _create_crop_parts() -> void:
    var leaf_material := StandardMaterial3D.new()
    leaf_material.albedo_color = Color(0.24, 0.48, 0.18)
    leaf_material.roughness = 0.9

    var fruit_material := StandardMaterial3D.new()
    fruit_material.albedo_color = Color(0.78, 0.22, 0.16) if crop_id == &"carrot" else Color(0.42, 0.20, 0.72)
    fruit_material.roughness = 0.85

    for i in range(3):
        var plant := MeshInstance3D.new()
        var plant_mesh: Mesh
        if crop_id == &"berry_bush":
            plant_mesh = SphereMesh.new()
        else:
            var stem := CylinderMesh.new()
            stem.top_radius = 0.035
            stem.bottom_radius = 0.07
            stem.height = 0.65
            plant_mesh = stem
        plant.mesh = plant_mesh
        plant.position = Vector3((float(i) - 1.0) * 0.32, 0.28, 0.0)
        plant.material_override = fruit_material if crop_id == &"carrot" else leaf_material
        add_child(plant)
        _plant_parts.append(plant)

func _update_growth_stage(force: bool = false) -> void:
    if planted_at <= 0.0:
        return
    var elapsed := Time.get_unix_time_from_system() - planted_at
    var stage := clampi(int(floor(float(elapsed) / grow_seconds * 3.0)), 0, 3)
    if not force and stage == _last_stage:
        return
    _last_stage = stage
    var growth := float(stage) / 3.0
    for index in range(_plant_parts.size()):
        var part := _plant_parts[index]
        part.visible = stage > 0
        if crop_id == &"berry_bush":
            part.scale = Vector3.ONE * (0.25 + growth * 0.75)
            part.position.y = 0.25 + growth * 0.25
        else:
            part.scale = Vector3(1.0, maxf(0.1, growth), 1.0)
            part.position.y = 0.12 + growth * 0.28
