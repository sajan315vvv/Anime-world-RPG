extends Node
class_name WildrootBuildingManager

signal piece_placed(item_id: StringName, position: Vector3)
signal placement_failed(item_id: StringName, reason: String)
signal storage_changed

const PIECES := {
    &"wooden_floor": {"size": Vector3(4.0, 0.22, 4.0), "color": Color(0.43, 0.27, 0.13)},
    &"wooden_wall": {"size": Vector3(4.0, 3.0, 0.22), "color": Color(0.50, 0.32, 0.17)},
    &"wooden_window": {"size": Vector3(4.0, 3.0, 0.22), "color": Color(0.42, 0.29, 0.16)},
    &"wooden_corner_post": {"size": Vector3(0.28, 3.0, 0.28), "color": Color(0.30, 0.18, 0.09)},
    &"wooden_door": {"size": Vector3(2.0, 2.6, 0.22), "color": Color(0.30, 0.19, 0.10)},
    &"wooden_roof": {"size": Vector3(4.4, 1.2, 4.4), "color": Color(0.25, 0.18, 0.12)},

    &"basic_shelter": {"size": Vector3(4.0, 2.8, 4.0), "color": Color(0.38, 0.25, 0.14)},
    &"wooden_chest": {"size": Vector3(1.2, 0.9, 0.9), "color": Color(0.34, 0.20, 0.09)}
}

var placed_count: int = 0
var preview_item: StringName = &""
var preview_player: Node3D
var preview_inventory: WildrootInventory
var preview_body: Node3D
var preview_material: StandardMaterial3D
var preview_valid: bool = false
var preview_position: Vector3 = Vector3.ZERO
var preview_rotation_y: float = 0.0
var preview_rotation_offset: float = 0.0

const ROOF_PITCH: float = 0.436332
const ROOF_PANEL_SIZE := Vector3(4.4, 0.18, 2.45)

func _process(_delta: float) -> void:
    if preview_item != &"" and is_instance_valid(preview_player):
        _update_preview()

func start_preview(item_id: StringName, inventory: WildrootInventory, player: Node3D) -> bool:
    cancel_preview()
    if not PIECES.has(item_id):
        placement_failed.emit(item_id, "This item cannot be placed.")
        return false
    if not is_instance_valid(inventory) or not is_instance_valid(player):
        placement_failed.emit(item_id, "Player or inventory is unavailable.")
        return false
    if not inventory.has_item(item_id, 1):
        placement_failed.emit(item_id, "Craft this building piece first.")
        return false

    preview_item = item_id
    preview_rotation_offset = 0.0
    preview_rotation_y = player.rotation.y
    preview_inventory = inventory
    preview_player = player
    var world := player.get_parent()
    if not is_instance_valid(world):
        cancel_preview()
        placement_failed.emit(item_id, "World is unavailable.")
        return false

    preview_body = Node3D.new()
    preview_body.name = "BuildingPreview"
    preview_material = StandardMaterial3D.new()
    preview_material.albedo_color = Color(0.2, 0.9, 0.35, 0.42)
    preview_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    preview_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    _build_preview_meshes(item_id)
    world.add_child(preview_body)
    _update_preview()
    return true

func _build_preview_meshes(item_id: StringName) -> void:
    if item_id == &"wooden_roof":
        _add_preview_box(ROOF_PANEL_SIZE, Vector3(0.0, 0.95, -1.0), Vector3(-ROOF_PITCH, 0.0, 0.0))
        _add_preview_box(ROOF_PANEL_SIZE, Vector3(0.0, 0.95, 1.0), Vector3(ROOF_PITCH, 0.0, 0.0))
        _add_preview_box(Vector3(4.5, 0.22, 0.45), Vector3(0.0, 0.86, 0.0))
    elif item_id == &"wooden_door":
        _add_preview_box(Vector3(0.22, 2.6, 0.22), Vector3(-0.89, 0.0, 0.0))
        _add_preview_box(Vector3(0.22, 2.6, 0.22), Vector3(0.89, 0.0, 0.0))
        _add_preview_box(Vector3(1.56, 0.22, 0.22), Vector3(0.0, 1.19, 0.0))
    elif item_id == &"wooden_window":
        _add_preview_box(Vector3(0.22, 3.0, 0.22), Vector3(-1.89, 0.0, 0.0))
        _add_preview_box(Vector3(0.22, 3.0, 0.22), Vector3(1.89, 0.0, 0.0))
        _add_preview_box(Vector3(3.56, 0.22, 0.22), Vector3(0.0, 1.39, 0.0))
        _add_preview_box(Vector3(3.56, 0.22, 0.22), Vector3(0.0, -1.39, 0.0))
    else:
        _add_preview_box(PIECES[item_id]["size"], Vector3.ZERO)


func _add_preview_box(component_size: Vector3, local_position: Vector3, local_rotation: Vector3 = Vector3.ZERO) -> void:
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = component_size
    mesh_instance.mesh = mesh
    mesh_instance.material_override = preview_material
    mesh_instance.position = local_position
    mesh_instance.rotation = local_rotation
    preview_body.add_child(mesh_instance)


func _update_preview() -> void:
    if not is_instance_valid(preview_body) or not is_instance_valid(preview_player):
        return
    var data: Dictionary = PIECES[preview_item]
    preview_rotation_y = preview_player.rotation.y + preview_rotation_offset
    var forward := -preview_player.global_basis.z
    forward.y = 0.0
    if forward.length_squared() < 0.001:
        forward = Vector3.FORWARD
    forward = forward.normalized()
    # Use the actual view direction so mobile camera-look controls also aim
    # the building preview. Fall back to the player facing direction if needed.
    var view_forward := -preview_player.global_basis.z
    var preview_camera := preview_player.get_node_or_null("CameraPivot/Camera3D") as Camera3D
    if is_instance_valid(preview_camera):
        view_forward = -preview_camera.global_basis.z
    view_forward.y = 0.0
    if view_forward.length_squared() < 0.001:
        view_forward = -preview_player.global_basis.z
        view_forward.y = 0.0
    view_forward = view_forward.normalized()
    preview_rotation_y = atan2(-view_forward.x, -view_forward.z) + preview_rotation_offset

    var candidate := preview_player.global_position + view_forward * 5.0
    candidate.x = snappedf(candidate.x, 2.0)
    candidate.z = snappedf(candidate.z, 2.0)
    _snap_to_existing_building(candidate)

    var space := preview_player.get_world_3d().direct_space_state
    var ray := PhysicsRayQueryParameters3D.create(
        candidate + Vector3.UP * 20.0,
        candidate - Vector3.UP * 30.0
    )
    ray.exclude = [preview_player.get_rid()]
    var hit := space.intersect_ray(ray)
    if hit.is_empty():
        preview_valid = false
        preview_body.visible = false
        return

    var half_height := float(data["size"].y) * 0.5
    preview_position = Vector3(candidate.x, float(hit.position.y) + half_height, candidate.z)
    preview_body.global_position = preview_position
    preview_body.rotation.y = preview_rotation_y
    preview_body.visible = true

    # Sample the four footprint corners; reject steep or uneven ground.
    var corner_heights: Array[float] = []
    var half_x := float(data["size"].x) * 0.42
    var half_z := float(data["size"].z) * 0.42
    var footprint_basis := Basis().rotated(Vector3.UP, preview_rotation_y)
    for corner in [Vector3(-half_x, 0.0, -half_z), Vector3(half_x, 0.0, -half_z),
            Vector3(-half_x, 0.0, half_z), Vector3(half_x, 0.0, half_z)]:
        var corner_world := Vector3(candidate.x, float(hit.position.y), candidate.z) + footprint_basis * corner
        var corner_ray := PhysicsRayQueryParameters3D.create(
            corner_world + Vector3.UP * 2.0,
            corner_world - Vector3.UP * 4.0
        )
        corner_ray.exclude = [preview_player.get_rid()]
        var corner_hit := space.intersect_ray(corner_ray)
        if corner_hit.is_empty():
            preview_valid = false
            preview_material.albedo_color = Color(0.95, 0.16, 0.12, 0.48)
            return
        corner_heights.append(float(corner_hit.position.y))
    var min_height := corner_heights[0]
    var max_height := corner_heights[0]
    for height in corner_heights:
        min_height = minf(min_height, height)
        max_height = maxf(max_height, height)
    if max_height - min_height > 0.35:
        preview_valid = false
        preview_material.albedo_color = Color(0.95, 0.16, 0.12, 0.48)
        return
    preview_position.y = (min_height + max_height) * 0.5 + float(data["size"].y) * 0.5
    var snapped := _get_foundation_snap(preview_item, candidate)
    if preview_item == &"wooden_corner_post" and snapped.is_empty():
        preview_valid = false
        preview_material.albedo_color = Color(0.95, 0.16, 0.12, 0.48)
        return
    var snap_foundation: StaticBody3D = null
    if not snapped.is_empty():
        preview_position = snapped["position"]
        preview_rotation_y = float(snapped["rotation_y"]) + preview_rotation_offset
        snap_foundation = snapped["foundation"]
    preview_body.global_position = preview_position
    preview_body.rotation.y = preview_rotation_y

    var check_shape := BoxShape3D.new()
    check_shape.size = Vector3(
        maxf(0.1, float(data["size"].x) - 0.18),
        maxf(0.1, float(data["size"].y) - 0.18),
        maxf(0.1, float(data["size"].z) - 0.18)
    )
    var query := PhysicsShapeQueryParameters3D.new()
    query.shape = check_shape
    query.transform = Transform3D(Basis().rotated(Vector3.UP, preview_rotation_y),
        preview_position + Vector3.UP * 0.10)
    query.exclude = [preview_player.get_rid()]
    if is_instance_valid(snap_foundation):
        query.exclude.append(snap_foundation.get_rid())
    # A roof is supported by the perimeter wall/frame pieces around its floor.
    # Ignore only those nearby supports; other roofs and obstacles still block placement.
    if preview_item == &"wooden_roof" and is_instance_valid(snap_foundation):
        for node in get_tree().get_nodes_in_group("wildroot_built_pieces"):
            if not node is StaticBody3D or node == snap_foundation:
                continue
            var support := node as StaticBody3D
            var support_id := StringName(support.get_meta("building_item_id", &""))
            if support_id not in [&"wooden_wall", &"wooden_door", &"wooden_window"]:
                continue
            var support_delta := Vector2(support.global_position.x - snap_foundation.global_position.x,
                support.global_position.z - snap_foundation.global_position.z)
            if support_delta.length() <= 2.65:
                query.exclude.append(support.get_rid())
    # Perpendicular wall/frame ends are allowed to meet at a shared corner.
    # Parallel overlaps and intersections away from endpoints remain invalid.
    if preview_item in [&"wooden_wall", &"wooden_door", &"wooden_window"]:
        for node in get_tree().get_nodes_in_group("wildroot_built_pieces"):
            if not node is StaticBody3D:
                continue
            var support := node as StaticBody3D
            var support_id := StringName(support.get_meta("building_item_id", &""))
            if support_id not in [&"wooden_wall", &"wooden_door", &"wooden_window"]:
                continue
            if _shares_perpendicular_wall_corner(support, preview_position, preview_rotation_y,
                    float(data["size"].x)):
                query.exclude.append(support.get_rid())
    query.collide_with_areas = false
    query.collide_with_bodies = true
    var overlaps := space.intersect_shape(query, 1)
    preview_valid = overlaps.is_empty()
    preview_material.albedo_color = Color(0.2, 0.9, 0.35, 0.42) if preview_valid else Color(0.95, 0.16, 0.12, 0.48)


func _shares_perpendicular_wall_corner(existing: StaticBody3D, candidate_position: Vector3,
        candidate_rotation: float, candidate_width: float) -> bool:
    var existing_id := StringName(existing.get_meta("building_item_id", &""))
    var existing_data: Dictionary = PIECES.get(existing_id, {})
    if existing_data.is_empty():
        return false
    if absf(existing.global_position.y - candidate_position.y) > 0.35:
        return false
    var candidate_axis := Basis().rotated(Vector3.UP, candidate_rotation) * Vector3.RIGHT
    var existing_axis := Basis().rotated(Vector3.UP, existing.rotation.y) * Vector3.RIGHT
    if absf(candidate_axis.dot(existing_axis)) > 0.25:
        return false
    var candidate_half := candidate_width * 0.5
    var existing_half := float(existing_data["size"].x) * 0.5
    var candidate_a := candidate_position - candidate_axis * candidate_half
    var candidate_b := candidate_position + candidate_axis * candidate_half
    var existing_a := existing.global_position - existing_axis * existing_half
    var existing_b := existing.global_position + existing_axis * existing_half
    for a in [candidate_a, candidate_b]:
        for b in [existing_a, existing_b]:
            var separation := Vector2(a.x - b.x, a.z - b.z).length()
            if separation <= 0.32:
                return true
    return false


func _snap_to_existing_building(candidate: Vector3) -> void:
    # Floors snap edge-to-edge; walls and doors snap to the perimeter of a nearby floor.
    var best_floor: StaticBody3D = null
    var best_distance := 7.0
    for node in get_tree().get_nodes_in_group("wildroot_built_pieces"):
        if not node is StaticBody3D:
            continue
        var piece := node as StaticBody3D
        if StringName(piece.get_meta("building_item_id", &"")) != &"wooden_floor":
            continue
        var flat_delta := Vector2(candidate.x - piece.global_position.x, candidate.z - piece.global_position.z)
        var distance := flat_delta.length()
        if distance < best_distance:
            best_distance = distance
            best_floor = piece
    if not is_instance_valid(best_floor):
        return

    var delta := Vector2(candidate.x - best_floor.global_position.x, candidate.z - best_floor.global_position.z)
    if preview_item == &"wooden_floor":
        if absf(delta.x) >= absf(delta.y):
            candidate.x = best_floor.global_position.x + (4.0 if delta.x >= 0.0 else -4.0)
            candidate.z = best_floor.global_position.z
        else:
            candidate.z = best_floor.global_position.z + (4.0 if delta.y >= 0.0 else -4.0)
            candidate.x = best_floor.global_position.x
    elif preview_item == &"wooden_wall" or preview_item == &"wooden_door" or preview_item == &"wooden_window":
        if absf(delta.x) >= absf(delta.y):
            candidate.x = best_floor.global_position.x + (2.11 if delta.x >= 0.0 else -2.11)
            candidate.z = best_floor.global_position.z
            preview_rotation_y = PI * 0.5 + preview_rotation_offset
        else:
            candidate.z = best_floor.global_position.z + (2.11 if delta.y >= 0.0 else -2.11)
            candidate.x = best_floor.global_position.x
            preview_rotation_y = preview_rotation_offset
        candidate.y = best_floor.global_position.y + 1.5
    candidate.x = snappedf(candidate.x, 0.5)
    candidate.z = snappedf(candidate.z, 0.5)


func _get_foundation_snap(item_id: StringName, candidate: Vector3) -> Dictionary:
    # Floors connect edge-to-edge. Walls and doors attach to a nearby floor edge.
    if item_id == &"wooden_roof":
        var nearest_roof_floor: StaticBody3D = null
        var roof_distance := 3.2
        for node in get_tree().get_nodes_in_group("wildroot_built_pieces"):
            if not node is StaticBody3D:
                continue
            var piece := node as StaticBody3D
            if StringName(piece.get_meta("building_item_id", &"")) != &"wooden_floor":
                continue
            var distance := Vector2(candidate.x - piece.global_position.x,
                candidate.z - piece.global_position.z).length()
            if distance < roof_distance:
                roof_distance = distance
                nearest_roof_floor = piece
        if not is_instance_valid(nearest_roof_floor):
            return {}
        # Eaves sit exactly on the top edge of a standard 3 m wall.
        var roof_y := nearest_roof_floor.global_position.y + 0.11 + 3.0
        return {"position": Vector3(nearest_roof_floor.global_position.x, roof_y,
            nearest_roof_floor.global_position.z),
            "rotation_y": nearest_roof_floor.rotation.y, "foundation": nearest_roof_floor}
    if item_id == &"wooden_corner_post":
        var corner_floor: StaticBody3D = null
        var corner_distance := 3.2
        for node in get_tree().get_nodes_in_group("wildroot_built_pieces"):
            if not node is StaticBody3D:
                continue
            var piece := node as StaticBody3D
            if StringName(piece.get_meta("building_item_id", &"")) != &"wooden_floor":
                continue
            var distance := Vector2(candidate.x - piece.global_position.x,
                candidate.z - piece.global_position.z).length()
            if distance < corner_distance:
                corner_distance = distance
                corner_floor = piece
        if not is_instance_valid(corner_floor):
            return {}
        var corner_basis := Basis().rotated(Vector3.UP, corner_floor.rotation.y)
        var local_corner := corner_basis.inverse() * (candidate - corner_floor.global_position)
        var corner_offset := Vector3(
            -2.0 if local_corner.x < 0.0 else 2.0, 0.0,
            -2.0 if local_corner.z < 0.0 else 2.0
        )
        var corner_position := corner_floor.global_position + corner_basis * corner_offset
        corner_position.y = corner_floor.global_position.y + 0.11 + 1.5
        return {"position": corner_position, "rotation_y": corner_floor.rotation.y,
            "foundation": corner_floor}
    if item_id not in [&"wooden_floor", &"wooden_wall", &"wooden_door", &"wooden_window"]:
        return {}
    var nearest_floor: StaticBody3D = null
    var nearest_distance := 3.2
    for node in get_tree().get_nodes_in_group("wildroot_built_pieces"):
        if not node is StaticBody3D:
            continue
        var piece := node as StaticBody3D
        if StringName(piece.get_meta("building_item_id", &"")) != &"wooden_floor":
            continue
        var distance := Vector2(candidate.x - piece.global_position.x,
            candidate.z - piece.global_position.z).length()
        if distance < nearest_distance:
            nearest_distance = distance
            nearest_floor = piece
    if not is_instance_valid(nearest_floor):
        return {}

    var floor_basis := Basis().rotated(Vector3.UP, nearest_floor.rotation.y)
    var local_delta := floor_basis.inverse() * (candidate - nearest_floor.global_position)
    var side_offset := Vector3.ZERO
    var result_rotation := nearest_floor.rotation.y
    if item_id == &"wooden_floor":
        if absf(local_delta.x) > absf(local_delta.z):
            side_offset.x = signf(local_delta.x if not is_zero_approx(local_delta.x) else 1.0) * 4.0
            result_rotation = nearest_floor.rotation.y
        else:
            side_offset.z = signf(local_delta.z if not is_zero_approx(local_delta.z) else 1.0) * 4.0
            result_rotation = nearest_floor.rotation.y
        var floor_position := nearest_floor.global_position + floor_basis * side_offset
        return {"position": Vector3(floor_position.x, nearest_floor.global_position.y, floor_position.z),
            "rotation_y": result_rotation, "foundation": nearest_floor}
    if absf(local_delta.x) > absf(local_delta.z):
        side_offset.x = signf(local_delta.x if not is_zero_approx(local_delta.x) else 1.0) * 2.0
        result_rotation += PI * 0.5
    else:
        side_offset.z = signf(local_delta.z if not is_zero_approx(local_delta.z) else 1.0) * 2.0
    var wall_position := nearest_floor.global_position + floor_basis * side_offset
    var floor_top := nearest_floor.global_position.y + 0.11
    var wall_height := float(PIECES[item_id]["size"].y)
    wall_position.y = floor_top + wall_height * 0.5
    return {"position": wall_position, "rotation_y": result_rotation, "foundation": nearest_floor}

func rotate_preview_clockwise() -> void:
    if preview_item == &"":
        return
    preview_rotation_offset += PI * 0.5
    _update_preview()

func confirm_preview() -> bool:
    if preview_item == &"":
        placement_failed.emit(&"", "Choose a building piece first.")
        return false
    _update_preview()
    if not preview_valid:
        placement_failed.emit(preview_item, "Cannot build here. Move to clear, flat ground.")
        return false
    if not is_instance_valid(preview_inventory) or not preview_inventory.has_item(preview_item, 1):
        placement_failed.emit(preview_item, "Building item is missing from inventory.")
        cancel_preview()
        return false

    var item_id := preview_item
    var world := preview_player.get_parent()
    var body := _create_piece(item_id)
    world.add_child(body)
    body.global_position = preview_position
    body.rotation.y = preview_rotation_y
    if not preview_inventory.remove_item(item_id, 1):
        body.queue_free()
        placement_failed.emit(item_id, "Could not use the building item.")
        cancel_preview()
        return false
    placed_count += 1
    piece_placed.emit(item_id, body.global_position)
    cancel_preview()
    return true

func cancel_preview() -> void:
    if is_instance_valid(preview_body):
        preview_body.queue_free()
    preview_body = null
    preview_material = null
    preview_item = &""
    preview_player = null
    preview_inventory = null
    preview_valid = false
    preview_rotation_y = 0.0
    preview_rotation_offset = 0.0

func get_save_data() -> Dictionary:
    var saved: Array[Dictionary] = []
    for node in get_tree().get_nodes_in_group("wildroot_built_pieces"):
        if not node is StaticBody3D:
            continue
        var body := node as StaticBody3D
        saved.append({
            "item_id": String(body.get_meta("building_item_id", &"")),
            "position": [body.global_position.x, body.global_position.y, body.global_position.z],
            "rotation_y": body.rotation.y,
            "storage": body.get_meta("chest_storage", {})
        })
    return {"pieces": saved}

func load_save_data(data: Dictionary) -> void:
    cancel_preview()
    for node in get_tree().get_nodes_in_group("wildroot_built_pieces"):
        if is_instance_valid(node):
            node.queue_free()
    placed_count = 0
    var saved: Array = data.get("pieces", [])
    for entry in saved:
        if typeof(entry) != TYPE_DICTIONARY:
            continue
        var item_id := StringName(entry.get("item_id", ""))
        var pos: Array = entry.get("position", [])
        if not PIECES.has(item_id) or pos.size() != 3:
            continue
        var body := _create_piece(item_id)
        get_tree().current_scene.add_child(body)
        body.global_position = Vector3(float(pos[0]), float(pos[1]), float(pos[2]))
        body.rotation.y = float(entry.get("rotation_y", 0.0))
        body.set_meta("chest_storage", entry.get("storage", {}))
        placed_count += 1


func dismantle_nearest_piece(player: Node3D, inventory: WildrootInventory, max_distance: float = 4.0) -> bool:
    if not is_instance_valid(player) or not is_instance_valid(inventory):
        return false
    var nearest: StaticBody3D = null
    var nearest_distance := max_distance
    for node in get_tree().get_nodes_in_group("wildroot_built_pieces"):
        if not node is StaticBody3D:
            continue
        var piece := node as StaticBody3D
        var distance := player.global_position.distance_to(piece.global_position)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest = piece
    if not is_instance_valid(nearest):
        placement_failed.emit(&"", "No building piece close enough to dismantle.")
        return false
    var item_id := StringName(nearest.get_meta("building_item_id", &""))
    if item_id == &"wooden_chest" and not get_chest_items(nearest).is_empty():
        placement_failed.emit(item_id, "Empty the chest before dismantling it.")
        return false
    var refunds: Dictionary = {
        &"wooden_floor": {&"wood": 2},
        &"wooden_wall": {&"wood": 3},
        &"wooden_door": {&"wood": 2},
        &"wooden_window": {&"wood": 3},
        &"wooden_corner_post": {&"wood": 1},
        &"wooden_roof": {&"wood": 4, &"fiber": 1},
        &"basic_shelter": {&"wood": 6, &"fiber": 3},
        &"wooden_chest": {&"wood": 4}
    }
    var reward: Dictionary = refunds.get(item_id, {})
    var new_slots := 0
    for refund_id in reward:
        var amount := int(reward[refund_id])
        if inventory.get_item_count(refund_id) + amount > inventory.stack_limit:
            placement_failed.emit(item_id, "A material stack is full. Make room before dismantling.")
            return false
        if inventory.get_item_count(refund_id) == 0:
            new_slots += 1
    if new_slots > inventory.get_remaining_slots():
        placement_failed.emit(item_id, "Inventory is full. Make room before dismantling.")
        return false
    for refund_id in reward:
        inventory.add_item(refund_id, int(reward[refund_id]))
    var removed_position := nearest.global_position
    nearest.queue_free()
    placed_count = maxi(0, placed_count - 1)
    piece_placed.emit(&"dismantled", removed_position)
    return true

func get_nearest_chest(player: Node3D, max_distance: float = 4.0) -> StaticBody3D:
    if not is_instance_valid(player):
        return null
    var nearest: StaticBody3D = null
    var nearest_distance := max_distance
    for node in get_tree().get_nodes_in_group("wildroot_built_pieces"):
        if not node is StaticBody3D:
            continue
        var chest := node as StaticBody3D
        if StringName(chest.get_meta("building_item_id", &"")) != &"wooden_chest":
            continue
        var distance := player.global_position.distance_to(chest.global_position)
        if distance <= nearest_distance:
            nearest = chest
            nearest_distance = distance
    return nearest

func get_chest_items(chest: StaticBody3D) -> Dictionary:
    if not is_instance_valid(chest):
        return {}
    var stored: Dictionary = chest.get_meta("chest_storage", {})
    return stored.duplicate(true)

func store_item(chest: StaticBody3D, inventory: WildrootInventory, item_id: StringName, amount: int = 1) -> bool:
    if not is_instance_valid(chest) or not is_instance_valid(inventory) or amount <= 0:
        return false
    if StringName(chest.get_meta("building_item_id", &"")) != &"wooden_chest":
        return false
    if not inventory.has_item(item_id, amount):
        return false
    var stored: Dictionary = chest.get_meta("chest_storage", {})
    var key := String(item_id)
    if int(stored.get(key, 0)) + amount > inventory.stack_limit:
        return false
    if not inventory.remove_item(item_id, amount):
        return false
    stored[key] = int(stored.get(key, 0)) + amount
    chest.set_meta("chest_storage", stored)
    storage_changed.emit()
    return true

func take_item(chest: StaticBody3D, inventory: WildrootInventory, item_id: StringName, amount: int = 1) -> bool:
    if not is_instance_valid(chest) or not is_instance_valid(inventory) or amount <= 0:
        return false
    if StringName(chest.get_meta("building_item_id", &"")) != &"wooden_chest":
        return false
    var stored: Dictionary = chest.get_meta("chest_storage", {})
    var key := String(item_id)
    if int(stored.get(key, 0)) < amount:
        return false
    if not inventory.add_item(item_id, amount):
        return false
    var remaining := int(stored[key]) - amount
    if remaining <= 0:
        stored.erase(key)
    else:
        stored[key] = remaining
    chest.set_meta("chest_storage", stored)
    storage_changed.emit()
    return true

func _create_piece(item_id: StringName) -> StaticBody3D:
    var data: Dictionary = PIECES[item_id]
    var body := StaticBody3D.new()
    body.name = "Built_%s_%03d" % [String(item_id), placed_count + 1]
    body.add_to_group("wildroot_built_pieces")
    body.set_meta("building_item_id", item_id)
    if item_id == &"wooden_chest":
        body.set_meta("chest_storage", {})
    if item_id == &"wooden_door":
        # Three separate frame pieces leave a walk-through opening.
        _add_box_component(body, Vector3(0.22, 2.6, 0.22),
            Vector3(-0.89, 0.0, 0.0), data["color"])
        _add_box_component(body, Vector3(0.22, 2.6, 0.22),
            Vector3(0.89, 0.0, 0.0), data["color"])
        _add_box_component(body, Vector3(1.56, 0.22, 0.22),
            Vector3(0.0, 1.19, 0.0), data["color"])
        return body

    if item_id == &"wooden_roof":
        # Two sloped roof planes form a lightweight gable with a capped ridge.
        _add_box_component(body, ROOF_PANEL_SIZE, Vector3(0.0, 0.95, -1.0), data["color"], Vector3(-ROOF_PITCH, 0.0, 0.0))
        _add_box_component(body, ROOF_PANEL_SIZE, Vector3(0.0, 0.95, 1.0), data["color"], Vector3(ROOF_PITCH, 0.0, 0.0))
        _add_box_component(body, Vector3(4.5, 0.22, 0.45), Vector3(0.0, 0.86, 0.0), data["color"])
        return body

    if item_id == &"wooden_corner_post":
        # Decorative corner post: visual only so it does not block wall placement.
        var post_mesh := BoxMesh.new()
        post_mesh.size = data["size"]
        var post_visual := MeshInstance3D.new()
        post_visual.mesh = post_mesh
        var post_material := StandardMaterial3D.new()
        post_material.albedo_color = data["color"]
        post_visual.material_override = post_material
        body.add_child(post_visual)
        return body

    if item_id == &"wooden_window":
        # Four frame pieces leave a broad window opening.
        _add_box_component(body, Vector3(0.22, 3.0, 0.22), Vector3(-1.89, 0.0, 0.0), data["color"])
        _add_box_component(body, Vector3(0.22, 3.0, 0.22), Vector3(1.89, 0.0, 0.0), data["color"])
        _add_box_component(body, Vector3(3.56, 0.22, 0.22), Vector3(0.0, 1.39, 0.0), data["color"])
        _add_box_component(body, Vector3(3.56, 0.22, 0.22), Vector3(0.0, -1.39, 0.0), data["color"])
        return body

    _add_box_component(body, data["size"], Vector3.ZERO, data["color"])
    return body

func _add_box_component(parent: StaticBody3D, component_size: Vector3,
        local_position: Vector3, component_color: Color,
        local_rotation: Vector3 = Vector3.ZERO) -> void:
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = component_size
    collision.shape = shape
    collision.position = local_position
    collision.rotation = local_rotation
    parent.add_child(collision)

    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = component_size
    var material := StandardMaterial3D.new()
    material.albedo_color = component_color
    material.roughness = 0.95
    mesh.material = material
    mesh_instance.mesh = mesh
    mesh_instance.position = local_position
    mesh_instance.rotation = local_rotation
    parent.add_child(mesh_instance)
