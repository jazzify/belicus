class_name LevelManager extends Node2D

@export var game_node: GameNode
# Map
@onready var map_width: int = GameState.settings.tile_map_size.x
@onready var map_height: int = GameState.settings.tile_map_size.y
@onready var battle_layer: MapLayerGenerator = $Maps/BattleMap
@onready var objectives_layer: ObjectivesGenerator = $Maps/Objectives
@onready var obstacles_layer: ObstaclesGenerator = $Maps/Obstacles
# Managers
@onready var battle_manager: BattleManager = $BattleManager

var astar_grid: AStarGrid2D = AStarGrid2D.new()

func _ready() -> void:
    EventBus.combat_ended.connect(end_level)
    _setup_map()
    _setup_astar()
    start_level()

func start_level() -> void:
    # TODO: Add loading screen
    var _scenario_data = {"ai_spawn_points": _setup_spawn_points(10)}
    battle_manager.initialize(astar_grid)
    battle_manager.start_combat(_scenario_data)

func end_level(is_victory: bool) -> void:
    var _rewards = calculate_rewards(is_victory)
    print(_rewards)
    queue_free()

func _setup_map() -> void:
    objectives_layer.generate_map(map_width, map_height)
    battle_layer.generate_map(map_width, map_height)
    obstacles_layer.generate_map(
        map_width,
        map_height,
        objectives_layer.get_objectives()
    )

func _setup_astar() -> AStarGrid2D:
    var _tile_size: Vector2 = Vector2(GameState.settings.TILE_SIZE, GameState.settings.TILE_SIZE)
    astar_grid.region = battle_layer.get_used_rect()
    astar_grid.cell_size = _tile_size
    astar_grid.offset = Vector2(_tile_size.x / 2.0, _tile_size.y / 2.0)
    astar_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
    astar_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
    astar_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    astar_grid.update()
    for cell in obstacles_layer.get_used_cells():
        astar_grid.set_point_solid(cell)
    return astar_grid

func _setup_spawn_points(
    max_points: int,
) -> Array[Vector2]:
    # TODO: Get directions, (TOP-LEFT, etc)
    var battle_map: Array[Vector2i] = battle_layer.get_used_cells()
    var spawn_points: Array[Vector2] = []
    var _current_points: int = 0
    for i in battle_map.size():
        if _current_points >= max_points:
            break
        var point = battle_map[i]
        if astar_grid.is_point_solid(point):
            continue
        spawn_points.append(battle_layer.map_to_local(point))
        _current_points += 1
    return spawn_points

func calculate_rewards(victory: bool) -> Dictionary:
    if not victory:
        return {"gold": 0, "experience": 0}

    var base_gold = (game_node.difficulty + 1) * 100
    return {"gold": ceili(base_gold),"experience": ceili(base_gold * 0.5)}
