class_name LevelManager extends Node2D

@export var game_node: GameNode
# Map
@onready var map_width: int = GameState.settings.tile_map_size.x
@onready var map_height: int = GameState.settings.tile_map_size.y
@onready var water_layer: WaterMapLayer = $Maps/Water
@onready var base_layer: MapLayerGenerator = $Maps/Base
@onready var objectives_layer: ObjectivesGenerator = $Maps/Objectives
@onready var obstacles_layer: ObstaclesGenerator = $Maps/Obstacles
# Managers
@onready var battle_manager: BattleManager = $BattleManager
@onready var ai_container: Node = $BattleManager/AIUnits
@onready var player_container: Node = $BattleManager/PlayerUnits

func _ready() -> void:
    EventBus.combat_ended.connect(end_level)
    start_level()

func start_level() -> void:
    # TODO: Add loading screen
    _setup_map()
    var _astar_grid = _setup_astar_grid()
    var _scenario_data = {
        "player": {
            "container": player_container,
            "spawn_points": _get_local_from_map(
                objectives_layer.get_objectives()["bases"].used_tiles[0]
            )
        },
        "ai": {
            "container": ai_container,
            "spawn_points": _get_local_from_map(
                objectives_layer.get_objectives()["bases"].used_tiles[1]
            )
        }
    }
    battle_manager.start_battle(_astar_grid, _scenario_data)

func end_level(is_victory: bool) -> void:
    var _rewards = _calculate_rewards(is_victory)
    print(_rewards)
    queue_free()

func _setup_map() -> void:
    water_layer.generate_map(map_width*3, map_height*4)
    objectives_layer.generate_map(map_width, map_height)
    base_layer.generate_map(map_width, map_height)
    obstacles_layer.generate_map(
        map_width,
        map_height,
        objectives_layer.get_objectives()
    )

func _setup_astar_grid() -> AStarGrid2D:
    var _tile_size: Vector2 = Vector2(
        GameState.settings.TILE_SIZE,
        GameState.settings.TILE_SIZE
    )
    var _astar_grid: AStarGrid2D = AStarGrid2D.new()
    _astar_grid.region = base_layer.get_used_rect()
    _astar_grid.cell_size = _tile_size
    _astar_grid.offset = Vector2(_tile_size.x / 2.0, _tile_size.y / 2.0)
    _astar_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
    _astar_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
    _astar_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    _astar_grid.update()
    for _cell in obstacles_layer.get_used_cells():
        _astar_grid.set_point_solid(_cell)
    return _astar_grid

func _get_local_from_map(positions: Array[Vector2i]) -> Array[Vector2]:
    var _local_pos: Array[Vector2] = []
    for _pos in positions:
        _local_pos.append(base_layer.map_to_local(_pos))
    return _local_pos
    
func _calculate_rewards(victory: bool) -> Dictionary[String, int]:
    if not victory:
        return {"gold": 0, "experience": 0}

    var base_gold = (game_node.difficulty + 1) * 100
    return {"gold": ceili(base_gold),"experience": ceili(base_gold * 0.5)}
    
    
