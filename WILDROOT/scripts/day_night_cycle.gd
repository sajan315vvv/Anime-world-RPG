extends Node3D
class_name WildrootDayNightCycle
signal time_changed(hour: float, day_number: int)
@export var day_length_minutes: float = 24.0
@export var sun: DirectionalLight3D
@export var environment: WorldEnvironment
@export var start_hour: float = 8.0
var hour: float
var day_number: int = 1
var cycle_paused: bool = false
func _ready() -> void:
    hour = fposmod(start_hour, 24.0)
    _update_sun()
func _process(delta: float) -> void:
    if cycle_paused or day_length_minutes <= 0.0:
        return
    hour += delta * 24.0 / (day_length_minutes * 60.0)
    if hour >= 24.0:
        hour = fposmod(hour, 24.0)
        day_number += 1
    _update_sun()
    time_changed.emit(hour, day_number)
func set_time(new_hour: float) -> void:
    hour = fposmod(new_hour, 24.0)
    _update_sun()
    time_changed.emit(hour, day_number)
func is_night() -> bool:
    return hour < 6.0 or hour >= 19.0
func _update_sun() -> void:
    if is_instance_valid(sun):
        sun.rotation_degrees.x = (hour / 24.0) * 360.0 - 90.0
        sun.light_energy = 0.12 if is_night() else 1.0
