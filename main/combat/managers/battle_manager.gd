class_name BattleManager extends Node2D

signal intent_ready(intent: ActionIntent)
signal next_turn(turn_owner: Unit.Owner)

enum TURN_STATE {
    NULL,
    SELECT,
    MOVE,
    ATTACK,
}

# Managers
@onready var units_manager: UnitsManager = $"../UnitsManager"
@onready var highlighter: Highlighter = $"../Highlighter"
var spawner: BattleSpawner
# Unit containers
var player_units: Array[Unit] = []
var ai_units: Array[Unit] = []
# State
var current_state: TURN_STATE
var selected_unit: Unit

var pfs: PathFindingSystem

func _ready() -> void:
    EventBus.end_turn.connect(_on_end_turn)
    current_state = TURN_STATE.NULL

func start_battle(
    _pfs: PathFindingSystem,
    scenario_data: Dictionary,
) -> void:
    pfs = _pfs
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
    if not unit:
        current_state = TURN_STATE.NULL
        highlighter.clear_all()
        return

    match current_state:
        TURN_STATE.NULL:
            _select_unit(unit)
            current_state = TURN_STATE.SELECT
        TURN_STATE.SELECT:
            # TODO: Move unit and transition to MOVE
            _select_unit(unit)

func _select_unit(unit: Unit):
    if unit.unit_owner == Unit.Owner.PLAYER:
        selected_unit = unit
        _show_movement_cells(unit)
        highlighter.select_unique(unit.grid_position, Highlighter.TYPE.SELECT)

func _show_movement_cells(unit: Unit):
    var _cells = _get_cells_in_range(
        unit.grid_position,
        unit.stats.current_move_points
    )
    highlighter.show_movement_range(_cells)
    
func _get_cells_in_range(origin: Vector2i, cells_range: int) -> Array[Vector2i]:
    var cells: Array[Vector2i] = []
    for x in range(-cells_range, cells_range + 1):
        for y in range(-cells_range, cells_range + 1):
            if pfs.is_point_solid(origin + Vector2i(x, y), true):
                continue
            if abs(x) + abs(y) <= cells_range:
                cells.append(origin + Vector2i(x, y))
    return cells
