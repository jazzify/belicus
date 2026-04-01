class_name LevelManager extends Node2D

@export var game_node: GameNode

# Controllers
@onready var player_input_controller: PlayerInputController = $PlayerInputController
# Map layers
@onready var water_layer: WaterMapLayer = $Maps/Water
@onready var base_layer: MapLayerGenerator = $Maps/Base
@onready var objectives_layer: ObjectivesGenerator = $Maps/Objectives
@onready var obstacles_layer: ObstaclesGenerator = $Maps/Obstacles
# Managers and unit containers
@onready var combat_camera: CombatCamera = $CombatCamera
@onready var battle_manager: BattleManager = $BattleManager
@onready var player_container: Node = $UnitsManager/PlayerUnits
@onready var ai_container: Node = $UnitsManager/AIUnits
# Systems
@onready var path_finding_system: PathFindingSystem = PathFindingSystem.new() 

var map_width: int
var map_height: int
var tile_size: int

func _ready() -> void:
    map_width = GameState.settings.tile_map_size.x
    map_height = GameState.settings.tile_map_size.y
    tile_size = GameState.settings.TILE_SIZE
    EventBus.combat_ended.connect(end_level)
    _setup_input_mappings()
    start_level()

func start_level() -> void:
    _generate_map()
    var map = _setup_map()
    path_finding_system.init_from_map(map)
    var scenario_data: Dictionary = _build_scenario_data()
    battle_manager.start_battle(path_finding_system, scenario_data)

func end_level(is_victory: bool) -> void:
    var rewards: Dictionary[String, int] = _calculate_rewards(is_victory)
    print(rewards)
    queue_free()

func _setup_input_mappings():
    player_input_controller.mouse_wheel_move.connect(
        combat_camera.handle_mouse_wheel
    )
    player_input_controller.mouse_click_at.connect(
        battle_manager._on_controller_click
    )

func _generate_map() -> void:
    # Water is decorative and covers a larger area than the playfield
    water_layer.generate_map(map_width * 3, map_height * 4)
    # Objectives must come before obstacles so the obstacle generator
    # can read the occupied footprints and leave them clear
    base_layer.generate_map(map_width, map_height)
    objectives_layer.generate_map(map_width, map_height)
    obstacles_layer.generate_map(
        map_width,
        map_height, 
        objectives_layer.get_objectives()
    )

func _setup_map() -> GeneratedMap:
    var map = GeneratedMap.new()
    map.width = map_width
    map.height = map_height
    map.base_layer = base_layer
    map.objectives = objectives_layer.get_used_cells()
    map.obstacles = obstacles_layer.get_used_cells()
    return map

func _build_scenario_data() -> Dictionary:
    var objectives: Dictionary[String, Dictionary] = objectives_layer.get_objectives()
    var base_tiles: Array = objectives["bases"].used_tiles
    return {
        "player": {
            "container": player_container,
            "spawn_points": _map_to_local(base_tiles[0]),
        },
        "ai": {
            "container": ai_container,
            "spawn_points": _map_to_local(base_tiles[1]),
        },
    }

func _map_to_local(tile_positions: Array[Vector2i]) -> Array[Vector2]:
    var result: Array[Vector2] = []
    for pos in tile_positions:
        result.append(base_layer.map_to_local(pos))
    return result

func _calculate_rewards(victory: bool) -> Dictionary[String, int]:
    if not victory:
        return { "gold": 0, "experience": 0 }
    var base_gold: float = (game_node.difficulty + 1) * 100
    return {
        "gold": ceili(base_gold),
        "experience": ceili(base_gold * 0.5),
    }
