class_name BattleManager extends Node2D

@onready var base_layer: TileMapLayer = $"../Maps/Base"

var spawner: BattleSpawner

func _ready() -> void:
    EventBus.end_turn.connect(_on_end_turn)

func start_battle(
    astar_grid: AStarGrid2D,
    scenario_data: Dictionary,
) -> void:
    spawner = BattleSpawner.new(
        astar_grid,
        base_layer,        
        scenario_data
    )
    spawner.spawn_units(
        BattleSpawner.UnitOwner.AI,
        BattleSpawner.UnitType.RIFLEMAN,
    )
    EventBus.combat_started.emit(scenario_data)

func _on_end_combat(victory: bool) -> void:
    EventBus.combat_ended.emit(victory)

func _on_end_turn() -> void:
    print("EndTurn")
