class_name GameCamera extends Camera2D

enum Mode { TACTICAL, COMBAT }

@export_category("Tactical Mode")
@export var tactical_edge_margin: int = 50
@export var tactical_base_speed: float = 800.0
@export var tactical_max_speed: float = 1200.0
@export var tactical_acceleration: float = 8.0
@export var tactical_friction: float = 10.0
@export var tactical_min_zoom: float = 0.5
@export var tactical_max_zoom: float = 2.0

@export_category("Combat Mode")
@export var combat_edge_margin: int = 50
@export var combat_move_speed: float = 600.0
@export var combat_follow_smoothness: float = 5.0
@export var combat_min_zoom: float = 0.8
@export var combat_max_zoom: float = 1.5

var _mode: Mode = Mode.TACTICAL
var _velocity: Vector2 = Vector2.ZERO
var _target_zoom: float = 2.0
var _can_move: bool = true
var _dragging: bool = false
var _last_mouse_pos: Vector2 = Vector2.ZERO

func _ready() -> void:
    # Connect to EventBus
    EventBus.combat_started.connect(_on_combat_started)
    EventBus.combat_ended.connect(_on_combat_ended)

func _process(delta: float) -> void:
    if not _can_move:
        return
    match _mode:
        Mode.TACTICAL:
            _process_tactical(delta)
        Mode.COMBAT:
            _process_combat(delta)

    # Apply zoom
    _clamp_position()
    zoom = zoom.lerp(Vector2.ONE * _target_zoom, 8.0 * delta)

func _unhandled_input(event: InputEvent) -> void:
    if not _can_move:
        return
    
    if event is InputEventMouseButton:
        _handle_mouse_button(event)
    
    if event is InputEventMouseMotion and _dragging:
        var delta = _last_mouse_pos - get_global_mouse_position()
        position += delta
        _last_mouse_pos = get_global_mouse_position()

func set_mode(new_mode: Mode) -> void:
    _mode = new_mode
    match _mode:
        Mode.TACTICAL:
            _target_zoom = tactical_max_zoom
        Mode.COMBAT:
            _target_zoom = combat_max_zoom

func focus_on(target_position: Vector2) -> void:
    position = target_position

func _handle_mouse_button(event: InputEventMouseButton) -> void:
    match event.button_index:
        MOUSE_BUTTON_WHEEL_UP:
            var max_z = _get_max_zoom()
            var min_z = _get_min_zoom()
            _target_zoom = clampf(_target_zoom + 0.1, min_z, max_z)
        MOUSE_BUTTON_WHEEL_DOWN:
            var max_z = _get_max_zoom()
            var min_z = _get_min_zoom()
            _target_zoom = clampf(_target_zoom - 0.1, min_z, max_z)
        MOUSE_BUTTON_MIDDLE:
            _dragging = event.pressed
            _last_mouse_pos = get_global_mouse_position()

func _process_tactical(delta: float) -> void:
    var input_dir = _get_input_direction()
    var speed = lerp(tactical_base_speed, tactical_max_speed, input_dir.length())
    var target_velocity = input_dir * speed
    _velocity = _velocity.lerp(target_velocity, tactical_acceleration * delta)
    position += _velocity * delta

func _process_combat(delta: float) -> void:
    var input_dir = _get_input_direction()
    _velocity = input_dir * combat_move_speed
    position += _velocity * delta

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

func _get_min_zoom() -> float:
    return tactical_min_zoom if _mode == Mode.TACTICAL else combat_min_zoom

func _get_max_zoom() -> float:
    return tactical_max_zoom if _mode == Mode.TACTICAL else combat_max_zoom

func _on_combat_started(_scenario_data: Dictionary) -> void:
    limit_bottom = GameState.settings.map_size.y
    set_mode(Mode.COMBAT)

func _on_combat_ended(_victory: bool) -> void:
    limit_bottom = GameState.settings.map_size.y * 2
    set_mode(Mode.TACTICAL)
