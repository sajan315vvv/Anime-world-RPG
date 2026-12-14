extends Control
## Responsive multi-touch controls. Left thumb steers; right thumb uses action buttons.
## Uses the same Input Map actions as keyboard controls.

const JOYSTICK_RADIUS := 86.0
const DEAD_ZONE := 0.16
const BUTTON_RADIUS := 43.0

var _joystick_finger: int = -1
var _joystick_origin: Vector2 = Vector2.ZERO
var _joystick_vector: Vector2 = Vector2.ZERO
var _button_fingers: Dictionary = {}
var _look_finger: int = -1
var _last_look_position: Vector2 = Vector2.ZERO
var _camera_pivot: Node3D
var _camera_pitch: float = -0.18
@export var look_sensitivity: float = 0.006
@export_range(-1.2, -0.05) var min_camera_pitch: float = -1.0
@export_range(0.05, 1.2) var max_camera_pitch: float = 0.45

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    _camera_pivot = get_node_or_null("/root/WILDROOT/Player/CameraPivot") as Node3D
    if is_instance_valid(_camera_pivot):
        _camera_pitch = _camera_pivot.rotation.x
    queue_redraw()

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        var touch := event as InputEventScreenTouch
        if touch.pressed:
            _begin_touch(touch.index, touch.position)
        else:
            _end_touch(touch.index)
    elif event is InputEventScreenDrag:
        var drag := event as InputEventScreenDrag
        _move_touch(drag.index, drag.position)

func _begin_touch(finger: int, position: Vector2) -> void:
    var size := get_viewport_rect().size
    if position.x < size.x * 0.48 and position.y > size.y * 0.35 and _joystick_finger == -1:
        _joystick_finger = finger
        _joystick_origin = _joystick_center(size)
        _update_joystick(position)
        queue_redraw()
        return

    var action := _button_at(position, size)
    if action != &"":
        _button_fingers[finger] = action
        Input.action_press(action)
        queue_redraw()
    elif position.x >= size.x * 0.48 and _look_finger == -1:
        _look_finger = finger
        _last_look_position = position

func _move_touch(finger: int, position: Vector2) -> void:
    if finger == _joystick_finger:
        _update_joystick(position)
    elif finger == _look_finger:
        _update_camera_look(position)

func _end_touch(finger: int) -> void:
    if finger == _look_finger:
        _look_finger = -1
    if finger == _joystick_finger:
        _joystick_finger = -1
        _joystick_vector = Vector2.ZERO
        _apply_joystick()
        queue_redraw()
    if _button_fingers.has(finger):
        var action: StringName = _button_fingers[finger]
        _button_fingers.erase(finger)
        var still_held := false
        for held_action in _button_fingers.values():
            if held_action == action:
                still_held = true
                break
        if not still_held:
            Input.action_release(action)
        queue_redraw()

func _update_camera_look(position: Vector2) -> void:
    if not is_instance_valid(_camera_pivot):
        return
    var drag_delta := position - _last_look_position
    _last_look_position = position
    _camera_pivot.rotation.y -= drag_delta.x * look_sensitivity
    _camera_pitch = clampf(_camera_pitch - drag_delta.y * look_sensitivity, min_camera_pitch, max_camera_pitch)
    _camera_pivot.rotation.x = _camera_pitch

func _joystick_center(size: Vector2) -> Vector2:
    return Vector2(125.0, size.y - 125.0)

func _update_joystick(position: Vector2) -> void:
    var offset := position - _joystick_origin
    if offset.length() > JOYSTICK_RADIUS:
        offset = offset.normalized() * JOYSTICK_RADIUS
    _joystick_vector = offset / JOYSTICK_RADIUS
    _apply_joystick()
    queue_redraw()

func _apply_joystick() -> void:
    var x := _joystick_vector.x
    var y := _joystick_vector.y
    _set_axis(&"move_left", maxf(0.0, -x))
    _set_axis(&"move_right", maxf(0.0, x))
    _set_axis(&"move_forward", maxf(0.0, -y))
    _set_axis(&"move_back", maxf(0.0, y))

func _set_axis(action: StringName, strength: float) -> void:
    if strength < DEAD_ZONE:
        Input.action_release(action)
    else:
        Input.action_press(action, strength)

func _button_at(position: Vector2, size: Vector2) -> StringName:
    var jump_pos := Vector2(size.x - 105.0, size.y - 125.0)
    var interact_pos := Vector2(size.x - 220.0, size.y - 95.0)
    var sprint_pos := Vector2(size.x - 115.0, size.y - 250.0)
    if position.distance_to(jump_pos) <= BUTTON_RADIUS:
        return &"jump"
    if position.distance_to(interact_pos) <= BUTTON_RADIUS:
        return &"interact"
    if position.distance_to(sprint_pos) <= BUTTON_RADIUS:
        return &"sprint"
    return &""

func _draw() -> void:
    var size := get_viewport_rect().size
    var center := _joystick_center(size)
    draw_circle(center, JOYSTICK_RADIUS, Color(0.08, 0.10, 0.13, 0.30))
    draw_arc(center, JOYSTICK_RADIUS, 0.0, TAU, 48, Color(0.85, 0.9, 1.0, 0.55), 3.0)
    draw_circle(center + _joystick_vector * JOYSTICK_RADIUS, 29.0, Color(0.8, 0.88, 1.0, 0.55))

    _draw_button(Vector2(size.x - 105.0, size.y - 125.0), "JUMP", &"jump")
    _draw_button(Vector2(size.x - 220.0, size.y - 95.0), "USE", &"interact")
    _draw_button(Vector2(size.x - 115.0, size.y - 250.0), "RUN", &"sprint")

func _draw_button(center: Vector2, label: String, action: StringName) -> void:
    var pressed := _button_fingers.values().has(action)
    var fill := Color(0.25, 0.62, 0.82, 0.62) if pressed else Color(0.08, 0.10, 0.13, 0.36)
    draw_circle(center, BUTTON_RADIUS, fill)
    draw_arc(center, BUTTON_RADIUS, 0.0, TAU, 36, Color(0.9, 0.94, 1.0, 0.65), 2.5)
    draw_string(ThemeDB.fallback_font, center + Vector2(-22.0, 5.0), label, HORIZONTAL_ALIGNMENT_CENTER, 46.0, 14, Color.WHITE)
