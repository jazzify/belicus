class_name PathFindingSystem extends Object

var _astar: AStarGrid2D
var _terrain: TileMapLayer

func init_from_map(map: GeneratedMap):
    _terrain = map.base_layer
    _setup_astar(map)

func is_point_solid(point: Vector2, is_local: bool = false) -> bool:
    var _point: Vector2i = point
    if !is_local:
        _point = _terrain.local_to_map(point)

    if _astar.is_in_bounds(_point.x, _point.y):
        return _astar.is_point_solid(_point)
    else:
        return true

func block_point(point: Vector2) -> void:
    _astar.set_point_solid(_terrain.local_to_map(point), true)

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
    _astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
    _astar.update()
    for cell in map.obstacles:
        _astar.set_point_solid(cell)
        # TODO: Rough terrain costs more movement points to enter
        #if terrain == TerrainType.ROUGH:
            #_astar.set_point_weight_scale(cell, 2.0)
