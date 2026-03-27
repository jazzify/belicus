@abstract
class_name GameCamera extends Camera2D

@export var base_speed: float
@export var max_speed: float
@export var acceleration: float
@export var min_zoom: float
@export var max_zoom: float
var can_move: bool = true

var _target_zoom: float = 2.0

@abstract
func _get_min_zoom() -> float
@abstract
func _get_max_zoom() -> float

func focus_on(target_position: Vector2) -> void:
    # TODO: Add smoothness
    position = target_position

func handle_mouse_wheel(event: InputEventMouseButton) -> void:
    match event.button_index:
        MOUSE_BUTTON_WHEEL_UP:
            _target_zoom = clampf(
                _target_zoom + 0.1,
                _get_min_zoom(),
                _get_max_zoom()
            )
        MOUSE_BUTTON_WHEEL_DOWN:
            _target_zoom = clampf(
                _target_zoom - 0.1,
                _get_min_zoom(),
                _get_max_zoom()
            )
            
func set_active(active: bool) -> void:
    can_move = active
    visible = active

func _get_input_direction() -> Vector2:
    var direction = Vector2.ZERO
    if Input.is_action_pressed("ui_up"):
        direction.y -= 1
    if Input.is_action_pressed("ui_down"):
        direction.y += 1
    if Input.is_action_pressed("ui_left"):
        direction.x -= 1
    if Input.is_action_pressed("ui_right"):
        direction.x += 1
    return direction.normalized()

func _clamp_position() -> void:
    var viewport_size = get_viewport_rect().size / zoom
    position.x = clamp(position.x, limit_left + viewport_size.x / 2, limit_right - viewport_size.x / 2)
    position.y = clamp(position.y, limit_top + viewport_size.y / 2, limit_bottom - viewport_size.y / 2)
