class_name TacticCamera extends GameCamera

var _velocity: Vector2 = Vector2.ZERO

func _ready() -> void:
    limit_bottom = GameState.settings.map_size.y * 2

func _process(delta: float) -> void:
    if not can_move: return
    _process_tactical(delta)
    _clamp_position()
    zoom = zoom.lerp(Vector2.ONE * _target_zoom, 8.0 * delta)

func _get_min_zoom() -> float:
    return min_zoom

func _get_max_zoom() -> float:
    return max_zoom

func _process_tactical(delta: float) -> void:
    var input_dir = _get_input_direction()
    var speed = lerp(base_speed, max_speed, input_dir.length())
    var target_velocity = input_dir * speed
    _velocity = _velocity.lerp(target_velocity, acceleration * delta)
    position += _velocity * delta
