class_name LevelManager extends Node2D

@export var game_node: GameNode

# Controllers
@onready var player_input_controller: PlayerInputController = $PlayerInputController
# Map
@onready var map_manager: MapManager = $MapManager
@onready var objectives_layer: ObjectivesGenerator = $MapManager/Objectives
@onready var base_layer: TileMapLayer = $MapManager/Base
# Combat
@onready var combat_camera: CombatCamera = $CombatCamera
@onready var battle_manager: BattleManager = $BattleManager
# Containers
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
    var map: GeneratedMap = map_manager.generate_map(
        map_width, map_height
    )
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
