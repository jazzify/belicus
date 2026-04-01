class_name BattleManager extends Node2D

signal intent_ready(intent: ActionIntent)
signal next_turn(turn_owner: Unit.Owner)

# Managers
@onready var units_manager: UnitsManager = $"../UnitsManager"
@onready var highlighter: Highlighter = $"../Highlighter"
var spawner: BattleSpawner
# Unit containers
var player_units: Array[Unit] = []
var ai_units: Array[Unit] = []

func _ready() -> void:
    EventBus.end_turn.connect(_on_end_turn)

func start_battle(
    pfs: PathFindingSystem,
    scenario_data: Dictionary,
) -> void:
    spawner = BattleSpawner.new(pfs, scenario_data)
    ai_units = spawner.spawn_units(Unit.Owner.AI, Unit.Type.RIFLEMAN)
    player_units = spawner.spawn_units(Unit.Owner.PLAYER, Unit.Type.RIFLEMAN)
    ai_units.append_array(player_units)
    for unit in ai_units:
        units_manager.set_unit_at_point(unit.grid_position, unit)
    next_turn.emit(Unit.Owner.PLAYER)

func _on_end_combat(victory: bool) -> void:
    EventBus.combat_ended.emit(victory)

func _on_end_turn() -> void:
    print("End turn")

func _on_controller_click(pos: Vector2i):
    var unit: Unit = units_manager.get_unit_at_point(pos)
    if unit and unit.unit_owner == Unit.Owner.PLAYER:
        #selected_unit = unit
        #state = State.UNIT_SELECTED
        highlighter.select_unique(unit.grid_position, Highlighter.TYPE.SELECT)
    else:
        highlighter.clear_all()
        #_cancel()
