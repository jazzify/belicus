class_name PathFindingSystem extends Node

var _astar: AStarGrid2D
var _terrain: TileMapLayer

func init_from_map(map: GeneratedMap):
    _terrain = map.base_layer
    _setup_astar(map)

func is_point_solid(point: Vector2, is_local: bool = false) -> bool:
    var _point: Vector2i = point
    if !is_local:
        _point = _terrain.local_to_map(point)
    if !_astar.is_in_bounds(_point.x, _point.y):
        return true
    return _astar.is_point_solid(_point)

func is_in_bounds(point: Vector2):
    var _point = _terrain.local_to_map(point)
    return _astar.is_in_bounds(_point.x, _point.y)

func block_point(point: Vector2i) -> void:
    _astar.set_point_solid(point, true)

func unblock_point(point: Vector2i) -> void:
    _astar.set_point_solid(point, false)

func calculate_path(from: Vector2i, to: Vector2i) -> PackedVector2Array:
    unblock_point(from)
    var path = local_to_map(_astar.get_point_path(from, to, false))
    block_point(from)
    return path

func get_local_from_map(map: Vector2i) -> Vector2:
    return _terrain.map_to_local(map)

func get_map_from_local(local: Vector2) -> Vector2i:
    return _terrain.local_to_map(local)

func map_to_local(tile_positions: Array[Vector2i]) -> Array[Vector2]:
    var result: Array[Vector2] = []
    for pos in tile_positions:
        result.append(_terrain.map_to_local(pos))
    return result

func local_to_map(tile_positions: Array[Vector2]) -> Array[Vector2i]:
    var result: Array[Vector2i] = []
    for pos in tile_positions:
        result.append(_terrain.local_to_map(pos))
    return result

func get_cells_in_range(origin: Vector2i, move_points: int) -> Array[Vector2i]:
    var visited: Dictionary[Vector2i, int] = {}
    var queue: Array = [{"cell": origin, "cost": 0}]
    visited[origin] = 0
    while not queue.is_empty():
        var current = queue.pop_front()
        for neighbor in _get_neighbors(current.cell):
            var new_cost: int = current.cost + _get_move_cost(neighbor)
            if new_cost >= move_points:
                continue
            if is_point_solid(neighbor, true):
                continue
            if visited.has(neighbor):
                continue
            visited[neighbor] = new_cost
            queue.append({"cell": neighbor, "cost": new_cost})
    visited.erase(origin)
    return visited.keys()

func _get_neighbors(cell: Vector2i) -> Array[Vector2i]:
    return [
        # Cardinal
        cell + Vector2i(1, 0),
        cell + Vector2i(-1, 0),
        cell + Vector2i(0, 1),
        cell + Vector2i(0, -1),
        # Diagonal
        cell + Vector2i(1, 1),
        cell + Vector2i(-1, 1),
        cell + Vector2i(1, -1),
        cell + Vector2i(-1, -1),
    ]

func _get_move_cost(_cell: Vector2i) -> int:
    # TODO: adjust - return terrain weight
    return 1

func _setup_astar(map: GeneratedMap):
    var cell_size: Vector2 = Vector2(
        GameState.settings.TILE_SIZE, 
        GameState.settings.TILE_SIZE
    )
    _astar = AStarGrid2D.new()
    _astar.region = _terrain.get_used_rect()
    _astar.cell_size = cell_size
    _astar.offset = cell_size / 2.0
    _astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
    _astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
    _astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_AT_LEAST_ONE_WALKABLE
    _astar.update()
    for cell in map.obstacles:
        _astar.set_point_solid(cell)
        # TODO: Rough terrain costs more movement points to enter
        #if terrain == TerrainType.ROUGH:
            #_astar.set_point_weight_scale(cell, 2.0)
