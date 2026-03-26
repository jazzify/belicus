class_name BattleManager extends Node2D

var spawner: BattleSpawner

var owner_turn: Unit.Owner = Unit.Owner.PLAYER

func _ready() -> void:
    EventBus.end_turn.connect(_on_end_turn)

func start_battle(
    pfs: PathFindingSystem,
    scenario_data: Dictionary,
) -> void:
    spawner = BattleSpawner.new(
        pfs,
        scenario_data
    )
    spawner.spawn_units(
        Unit.Owner.AI,
        Unit.Type.RIFLEMAN,
    )
    EventBus.combat_started.emit(scenario_data)
    
func _on_end_combat(victory: bool) -> void:
    EventBus.combat_ended.emit(victory)

func _on_end_turn() -> void:
    print("End turn")
