class_name BattleManager extends Node2D

@onready var ai_units_container: Node = $AIUnits
@onready var player_units_container: Node = $PlayerUnits

@onready var astar_grid: AStarGrid2D

var spawner: BattleSpawner = BattleSpawner.new()
var unit_ai_alive: int = 0
var unit_player_alive: int = 0

func _ready() -> void:
    EventBus.unit_spawn_requested.connect(_on_unit_spawn_requested)

func initialize(
    _astar_grid: AStarGrid2D,
):
    astar_grid = _astar_grid

func start_combat(
    scenario_data: Dictionary
) -> void:
    _clear_units()
    _spawn_ai(8, scenario_data["ai_spawn_points"])
    EventBus.combat_started.emit(scenario_data)

func _clear_units():
    for child in ai_units_container.get_children():
        child.queue_free()
    for child in player_units_container.get_children():
        child.queue_free()
    unit_ai_alive = 0
    unit_player_alive = 0

func _spawn_ai(num_ai: int, ai_spawn_points: Array[Vector2]):
    var _used_spawns: Array[Vector2] = []
    ai_spawn_points.shuffle()
    for i in num_ai:
        if ai_spawn_points:
            var _spawn_point = ai_spawn_points.pop_back()
            spawner.spawn_unit(
                BattleSpawner.UnitGroup.AI,
                ai_units_container,
                _spawn_point
            )
            _used_spawns.append(_spawn_point)
            unit_ai_alive += 1

func _end_combat(victory: bool) -> void:
    EventBus.combat_ended.emit(victory)

func _on_unit_spawn_requested():
    print("unit requested")
