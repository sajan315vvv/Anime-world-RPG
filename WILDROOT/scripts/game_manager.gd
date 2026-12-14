extends Node3D
## WILDROOT starter controller.
## This is a project foundation, not the finished survival game.

var world_day: int = 1
var elapsed_game_seconds: float = 0.0
var is_paused: bool = false

func _ready() -> void:
    print("WILDROOT: SURVIVAL FRONTIER — foundation loaded.")
    print("Current milestone: Phase 0 / project foundation.")

func _process(delta: float) -> void:
    if is_paused:
        return
    elapsed_game_seconds += delta

func set_paused(value: bool) -> void:
    is_paused = value
    get_tree().paused = value
