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
    _add_trail_and_landmark()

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

func _add_trail_and_landmark() -> void:
    # A visible dirt trail follows the cleared north-south walking lane.
    var trail_mesh := PlaneMesh.new()
    trail_mesh.size = Vector2(4.2, region_size - 8.0)
    var trail_material := StandardMaterial3D.new()
    trail_material.albedo_color = Color(0.34, 0.25, 0.16)
    trail_material.roughness = 1.0
    trail_mesh.material = trail_material
    var trail := MeshInstance3D.new()
    trail.name = "ForestDirtTrail"
    trail.mesh = trail_mesh
    trail.position = Vector3(0.0, 0.025, 0.0)
    trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(trail)

    # Small stone arch landmark beside the trail, leaving the route unobstructed.
    var stone_material := StandardMaterial3D.new()
    stone_material.albedo_color = Color(0.39, 0.40, 0.37)
    stone_material.roughness = 1.0
    _add_landmark_block("TrailMarkerLeft", Vector3(1.0, 3.0, 1.1), Vector3(10.0, 1.5, -82.0), stone_material)
    _add_landmark_block("TrailMarkerRight", Vector3(1.0, 3.0, 1.1), Vector3(14.0, 1.5, -82.0), stone_material)
    _add_landmark_block("TrailMarkerTop", Vector3(4.8, 0.9, 1.2), Vector3(12.0, 3.3, -82.0), stone_material)

func _add_landmark_block(block_name: String, block_size: Vector3,
        block_position: Vector3, material: Material) -> void:
    var mesh := BoxMesh.new()
    mesh.size = block_size
    mesh.material = material
    var marker := MeshInstance3D.new()
    marker.name = block_name
    marker.mesh = mesh
    marker.position = block_position
    marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    add_child(marker)
