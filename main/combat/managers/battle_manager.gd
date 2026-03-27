class_name BattleManager extends Node2D

@onready var player_units_container: Node = $PlayerUnits
@onready var ai_units_container: Node = $AIUnits

var spawner: BattleSpawner
var waiting_user_input: bool = false

var player_units: Array[Unit] = []
var ai_units: Array[Unit] = []

var _occupied: Dictionary = {}

func _ready() -> void:
    EventBus.end_turn.connect(_on_end_turn)

func start_battle(
    pfs: PathFindingSystem,
    scenario_data: Dictionary,
) -> void:
    EventBus.combat_started.emit(scenario_data)
    spawner = BattleSpawner.new(
        pfs,
        scenario_data
    )
    ai_units = spawner.spawn_units(
        Unit.Owner.AI,
        Unit.Type.RIFLEMAN,
    )
    player_units = spawner.spawn_units(
        Unit.Owner.PLAYER,
        Unit.Type.RIFLEMAN,
    )
    ai_units.append_array(player_units)
    for unit in ai_units:
        register_unit(unit)
    start_turn(Unit.Owner.PLAYER)

func start_turn(owner_turn: Unit.Owner):
    var container = ai_units_container
    if owner_turn == Unit.Owner.PLAYER:
        container = player_units_container
    var _units = _get_units_from(container)

func register_unit(unit: Unit) -> void:
    _occupied[unit.grid_position] = unit

func get_unit_at(point: Vector2i):
    return _occupied.get(point, null)

func _get_units_from(container: Node) -> Array[Unit]:
    var units: Array[Unit] = []
    for node in container.get_children():
        if node is Unit:
            units.append(node)
    return units

func _on_end_combat(victory: bool) -> void:
    EventBus.combat_ended.emit(victory)

func _on_end_turn() -> void:
    print("End turn")
