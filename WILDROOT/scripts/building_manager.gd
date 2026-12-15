extends Node
class_name WildrootBuildingManager

signal piece_placed(item_id: StringName, position: Vector3)
signal placement_failed(item_id: StringName, reason: String)

const PIECES := {
    &"wooden_floor": {"size": Vector3(4.0, 0.22, 4.0), "color": Color(0.43, 0.27, 0.13)},
    &"wooden_wall": {"size": Vector3(4.0, 3.0, 0.22), "color": Color(0.50, 0.32, 0.17)},
    &"wooden_door": {"size": Vector3(2.0, 2.6, 0.22), "color": Color(0.30, 0.19, 0.10)},
    &"basic_shelter": {"size": Vector3(4.0, 2.8, 4.0), "color": Color(0.38, 0.25, 0.14)},
    &"wooden_chest": {"size": Vector3(1.2, 0.9, 0.9), "color": Color(0.34, 0.20, 0.09)}
}

var placed_count: int = 0

func place_piece(item_id: StringName, inventory: WildrootInventory, player: Node3D) -> bool:
    if not PIECES.has(item_id):
        placement_failed.emit(item_id, "This item cannot be placed.")
        return false
    if not is_instance_valid(inventory) or not is_instance_valid(player):
        placement_failed.emit(item_id, "Player or inventory is unavailable.")
        return false
    if not inventory.has_item(item_id, 1):
        placement_failed.emit(item_id, "Craft this building piece first.")
        return false

    var data: Dictionary = PIECES[item_id]
    var forward := -player.global_basis.z
    forward.y = 0.0
    forward = forward.normalized()
    var target := player.global_position + forward * 5.0
    target.x = snappedf(target.x, 2.0)
    target.z = snappedf(target.z, 2.0)

    var world := player.get_parent()
    if not is_instance_valid(world):
        placement_failed.emit(item_id, "World is unavailable.")
        return false

    var body := StaticBody3D.new()
    body.name = "Built_%s_%03d" % [String(item_id), placed_count + 1]
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = data["size"]
    collision.shape = shape
    body.add_child(collision)

    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = data["size"]
    var material := StandardMaterial3D.new()
    material.albedo_color = data["color"]
    material.roughness = 0.95
    mesh.material = material
    mesh_instance.mesh = mesh
    body.add_child(mesh_instance)

    body.position = Vector3(target.x, float(data["size"].y) * 0.5, target.z)
    body.rotation.y = player.rotation.y
    world.add_child(body)
    if not inventory.remove_item(item_id, 1):
        body.queue_free()
        placement_failed.emit(item_id, "Could not use the building item.")
        return false
    placed_count += 1
    piece_placed.emit(item_id, body.global_position)
    return true
