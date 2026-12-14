extends Node
class_name WildrootSurvivalStats

## Starter survival component. Values are clamped to 0..100.
## Connect depleted signals to the game's UI/gameplay later.

signal stat_changed(stat_name: StringName, value: float)
signal health_depleted
signal needs_depleted(stat_name: StringName)

@export_range(1.0, 100.0) var max_health: float = 100.0
@export_range(0.0, 10.0) var hunger_loss_per_minute: float = 1.2
@export_range(0.0, 10.0) var thirst_loss_per_minute: float = 1.8

var health: float = 100.0
var hunger: float = 100.0
var thirst: float = 100.0
var stamina: float = 100.0
var temperature: float = 50.0
var _health_signal_sent: bool = false
var _depleted_needs: Dictionary = {}

func _ready() -> void:
    health = max_health

func _process(delta: float) -> void:
    change_need(&"hunger", -hunger_loss_per_minute * delta / 60.0)
    change_need(&"thirst", -thirst_loss_per_minute * delta / 60.0)
    if hunger <= 0.0 or thirst <= 0.0:
        change_health(-2.0 * delta)

func change_need(stat_name: StringName, amount: float) -> void:
    var current := _get_stat(stat_name)
    if current < 0.0:
        push_warning("Unknown survival stat: %s" % stat_name)
        return
    var updated := clampf(current + amount, 0.0, 100.0)
    _set_stat(stat_name, updated)
    stat_changed.emit(stat_name, updated)

    if updated <= 0.0 and not _depleted_needs.has(stat_name):
        _depleted_needs[stat_name] = true
        needs_depleted.emit(stat_name)
    elif updated > 0.0:
        _depleted_needs.erase(stat_name)

func change_health(amount: float) -> void:
    health = clampf(health + amount, 0.0, max_health)
    stat_changed.emit(&"health", health)
    if health <= 0.0 and not _health_signal_sent:
        _health_signal_sent = true
        health_depleted.emit()
    elif health > 0.0:
        _health_signal_sent = false

func change_stamina(amount: float) -> void:
    stamina = clampf(stamina + amount, 0.0, 100.0)
    stat_changed.emit(&"stamina", stamina)

func set_temperature(value: float) -> void:
    temperature = clampf(value, 0.0, 100.0)
    stat_changed.emit(&"temperature", temperature)

func restore_food(hunger_amount: float, health_amount: float = 0.0) -> void:
    change_need(&"hunger", hunger_amount)
    change_health(health_amount)

func drink(water_amount: float) -> void:
    change_need(&"thirst", water_amount)

func _get_stat(stat_name: StringName) -> float:
    match stat_name:
        &"hunger": return hunger
        &"thirst": return thirst
        &"stamina": return stamina
        &"temperature": return temperature
        _: return -1.0

func _set_stat(stat_name: StringName, value: float) -> void:
    match stat_name:
        &"hunger": hunger = value
        &"thirst": thirst = value
        &"stamina": stamina = value
        &"temperature": temperature = value
