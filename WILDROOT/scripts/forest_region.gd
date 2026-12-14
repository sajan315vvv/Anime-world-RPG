extends Node3D
## Lightweight procedural forest dressing for the first playable region.
## Uses MultiMesh batches so repeated low-poly props stay inexpensive.

@export_range(64.0, 512.0, 16.0) var region_size: float = 256.0
@export_range(10, 300) var tree_count: int = 110
@export_range(10, 400) var shrub_count: int = 150
@export_range(5, 120) var rock_count: int = 45

var _rng := RandomNumberGenerator.new()

func _ready() -> void:
    _rng.seed = 3152026
    _add_tree_layer()
    _add_scatter_layer("Shrubs", _make_shrub_mesh(), shrub_count, 0.35, 0.8, 0.35, Color(0.22, 0.42, 0.19))
    _add_scatter_layer("ForestRocks", _make_rock_mesh(), rock_count, 0.45, 1.25, 0.35, Color(0.38, 0.39, 0.37))

func _add_tree_layer() -> void:
    var trunk := CylinderMesh.new()
    trunk.top_radius = 0.16
    trunk.bottom_radius = 0.25
    trunk.height = 2.2
    var trunk_material := StandardMaterial3D.new()
    trunk_material.albedo_color = Color(0.28, 0.18, 0.11)
    trunk_material.roughness = 1.0
    _add_scatter_layer("TreeTrunks", trunk, tree_count, 0.8, 1.25, 1.1, trunk_material.albedo_color, trunk_material)

    var crown := SphereMesh.new()
    crown.radius = 1.0
    crown.height = 2.0
    var crown_material := StandardMaterial3D.new()
    crown_material.albedo_color = Color(0.16, 0.36, 0.17)
    crown_material.roughness = 1.0
    _add_scatter_layer("TreeCanopies", crown, tree_count, 1.0, 1.65, 3.0, crown_material.albedo_color, crown_material)

func _make_shrub_mesh() -> Mesh:
    var mesh := SphereMesh.new()
    mesh.radius = 0.55
    mesh.height = 1.0
    return mesh

func _make_rock_mesh() -> Mesh:
    var mesh := SphereMesh.new()
    mesh.radius = 0.65
    mesh.height = 1.1
    return mesh

func _add_scatter_layer(layer_name: String, mesh: Mesh, count: int,
        min_scale: float, max_scale: float, y_offset: float,
        tint: Color, supplied_material: Material = null) -> void:
    var material := supplied_material
    if material == null:
        var generated := StandardMaterial3D.new()
        generated.albedo_color = tint
        generated.roughness = 1.0
        material = generated
    mesh = mesh.duplicate()
    mesh.surface_set_material(0, material)

    var multimesh := MultiMesh.new()
    multimesh.transform_format = MultiMesh.TRANSFORM_3D
    multimesh.mesh = mesh
    multimesh.instance_count = count

    var created := 0
    var attempts := 0
    while created < count and attempts < count * 12:
        attempts += 1
        var half := region_size * 0.5
        var x := _rng.randf_range(-half, half)
        var z := _rng.randf_range(-half, half)

        # Keep the player start area and a simple central walking lane open.
        if Vector2(x, z).length() < 15.0:
            continue
        if absf(x) < 5.5:
            continue

        var scale_value := _rng.randf_range(min_scale, max_scale)
        var rotation := Basis(Vector3.UP, _rng.randf_range(0.0, TAU))
        var basis := rotation.scaled(Vector3.ONE * scale_value)
        var transform := Transform3D(basis, Vector3(x, y_offset * scale_value, z))
        multimesh.set_instance_transform(created, transform)
        created += 1

    multimesh.instance_count = created
    var layer := MultiMeshInstance3D.new()
    layer.name = layer_name
    layer.multimesh = multimesh
    layer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    add_child(layer)
