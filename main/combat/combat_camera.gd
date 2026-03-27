class_name CombatCamera extends GameCamera

var move_speed: float = 600.0

var _velocity: Vector2 = Vector2.ZERO

func _ready() -> void:
    limit_bottom = GameState.settings.map_size.y + 100
    limit_right = GameState.settings.map_size.x + 100

func _process(delta: float) -> void:
    if not can_move: return
    _process_combat(delta)
    _clamp_position()
    zoom = zoom.lerp(Vector2.ONE * _target_zoom, 8.0 * delta)

func _get_max_zoom() -> float:
    return max_zoom

func _get_min_zoom() -> float:
    return min_zoom

func _process_combat(delta: float) -> void:
    var input_dir = _get_input_direction()
    _velocity = input_dir * move_speed
    position += _velocity * delta
