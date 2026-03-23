class_name PathsGenerator extends Object

const DRUNK_WALK_BIAS: float = 0.5  # 0.5 = fully random, 1.0 = straight line
const WAYPOINT_MARGIN: float = 0.10 # keeps waypoints away from map edges

var map_width: int
var map_height: int

func _init(_map_width: int, _map_height: int) -> void:
    map_width = _map_width
    map_height = _map_height

func generate_walkable_paths(
    from: Vector2i,
    to: Vector2i,
    path_count: int
) -> Array[Array]:
    var paths: Array[Array] = []
    for i in range(path_count):
        var waypoint: Vector2i = _random_waypoint()
        var segment_a: Array[Vector2i] = _drunk_walk(from, waypoint)
        var segment_b: Array[Vector2i] = _drunk_walk(waypoint, to)
        segment_a.append_array(segment_b)
        paths.append(segment_a)
    return paths

func _random_waypoint() -> Vector2i:
    var margin_x := int(map_width * WAYPOINT_MARGIN)
    var margin_y := int(map_height * WAYPOINT_MARGIN)
    return Vector2i(
        randi_range(margin_x, map_width - margin_x - 1),
        randi_range(margin_y, map_height - margin_y - 1)
    )

func _drunk_walk(
    from: Vector2i,
    to: Vector2i,
) -> Array[Vector2i]:
    var path: Array[Vector2i] = []
    var current: Vector2i = from
    var max_steps: int = map_width * map_height
    while current != to and path.size() < max_steps:
        path.append(current)
        current = _step_toward(current, to)
    path.append(to)
    return path

func _step_toward(
    current: Vector2i,
    target: Vector2i,
) -> Vector2i:
    var diff := target - current
    # Build cardinal-only biased step: pick the dominant axis, or random axis if equal
    var biased_step: Vector2i
    if abs(diff.x) > abs(diff.y):
        biased_step = Vector2i(sign(diff.x), 0)
    elif abs(diff.y) > abs(diff.x):
        biased_step = Vector2i(0, sign(diff.y))
    else:
        # Equidistant on both axes — pick one randomly to avoid determinism
        biased_step = Vector2i(sign(diff.x), 0) if randi() % 2 == 0 else Vector2i(0, sign(diff.y))
    var random_dirs := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
    var drunk_step: Vector2i = random_dirs[randi() % random_dirs.size()]
    return _clamp_to_map(current + (biased_step if randf() < DRUNK_WALK_BIAS else drunk_step))

func _clamp_to_map(pos: Vector2i) -> Vector2i:
    return Vector2i(
        clampi(pos.x, 0, map_width - 1),
        clampi(pos.y, 0, map_height - 1)
    )
