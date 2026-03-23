class_name BattleManager extends Node2D

@onready var ai_units_container: Node = $AIUnits
@onready var player_units_container: Node = $PlayerUnits

const SQUAD_SIZE: int = 9

func _ready() -> void:
    EventBus.unit_spawn_requested.connect(_on_unit_spawn_requested)
    _clear_units()

func start_battle(
    scenario_data: Dictionary,
    astar_grid: AStarGrid2D
) -> void:
    var spawner: BattleSpawner = BattleSpawner.new(
        astar_grid
    )
    spawner.spawn_units(
        SQUAD_SIZE,
        BattleSpawner.UnitGroup.AI,
        ai_units_container,
        scenario_data.ai_spawn_points,
    )
    EventBus.combat_started.emit(scenario_data)

func _clear_units() -> void:
    _free_container(ai_units_container)
    _free_container(player_units_container)

func _free_container(container: Node) -> void:
    for child in container.get_children():
        child.queue_free()

func _end_combat(victory: bool) -> void:
    EventBus.combat_ended.emit(victory)

func _on_unit_spawn_requested() -> void:
    print("unit requested")
