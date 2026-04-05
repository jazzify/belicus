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

func unblock_point(point: Vector2) -> void:
    _astar.set_point_solid(_terrain.local_to_map(point), false)

func calculate_path(from: Vector2, to: Vector2) -> PackedVector2Array:
    return _astar.get_point_path(from, to, false)

func get_map_from_local(local: Vector2) -> Vector2i:
    return _terrain.local_to_map(local)

func _setup_astar(map: GeneratedMap) -> AStarGrid2D:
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
    return _astar
