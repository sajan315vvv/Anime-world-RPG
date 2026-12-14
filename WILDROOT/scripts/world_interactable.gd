extends Area3D
class_name WildrootWorldInteractable

signal interaction_requested(actor: Node)

@export var interaction_label: String = "Interact"
@export var one_time_only: bool = false

var _already_used: bool = false

func can_interact(_actor: Node) -> bool:
    return not (one_time_only and _already_used)

func interact(actor: Node) -> void:
    if not can_interact(actor):
        return
    _already_used = true
    interaction_requested.emit(actor)

func get_interaction_label() -> String:
    return interaction_label
