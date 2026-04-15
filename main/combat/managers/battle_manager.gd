class_name BattleManager extends Node2D

signal next_turn(turn_owner: Unit.Owner)

enum TurnState {
    NULL,
    SELECT,
    MOVE,
    ATTACK,
}

# Managers
@onready var pfs: PathFindingSystem = $"../PathFindingSystem"
@onready var map_manager: MapManager = $"../MapManager"
@onready var units_manager: UnitsManager = $"../UnitsManager"
@onready var highlighter: Highlighter = $"../MapManager/Highlighter"
var spawner: BattleSpawner
# Unit containers
var player_units: Array[Unit] = []
var ai_units: Array[Unit] = []
# State
var current_state: TurnState
var selected_unit: Unit
var reachable_cells: Array[Vector2i]

func _ready() -> void:
    EventBus.end_turn.connect(end_turn)
    current_state = TurnState.NULL

# Public API
func start_battle(scenario_data: Dictionary) -> void:
    spawner = BattleSpawner.new(pfs, scenario_data)
    ai_units = spawner.spawn_units(Unit.Owner.AI, Unit.Type.RIFLEMAN)
    player_units = spawner.spawn_units(Unit.Owner.PLAYER, Unit.Type.RIFLEMAN)
    ai_units.append_array(player_units)
    for unit in ai_units:
        units_manager.set_unit_at_point(unit)
    next_turn.emit(Unit.Owner.PLAYER)

func end_turn() -> void:
    print("End turn")

# Input controllers
func _on_controller_hover(pos: Vector2):
    if !pfs.is_in_bounds(pos):
        return
    var map_pos: Vector2i = pfs.get_map_from_local(pos)
    match current_state:
        TurnState.SELECT: _hover_select(map_pos)
        _: highlighter.handle_hover(map_pos)

func _on_controller_click(pos: Vector2):
    if not pfs.is_in_bounds(pos):
        return
    var map_pos = pfs.get_map_from_local(pos)
    var unit: Unit = units_manager.get_unit_at_point(map_pos)
    match current_state:
        TurnState.NULL: _click_null(unit)
        TurnState.SELECT: _click_select(unit, map_pos)
        
# State transitions
func _select_unit(unit: Unit) -> void:
    selected_unit = unit
    reachable_cells = unit.get_reachable_cells()
    highlighter.clear_all()
    highlighter.highlight(reachable_cells, Highlighter.Type.MOVE)
    current_state = TurnState.SELECT

func _move_unit(map_pos: Vector2i):
    current_state = TurnState.MOVE
    highlighter.clear_all()
    await units_manager.move_unit(selected_unit, map_pos)
    _deselect()

func _deselect() -> void:
    selected_unit = null
    reachable_cells.clear()
    highlighter.clear_all()
    current_state = TurnState.NULL

# State handling
func _click_null(unit: Unit) -> void:
    if unit and unit.unit_owner == Unit.Owner.PLAYER:
        _select_unit(unit)

func _click_select(unit: Unit, map_pos: Vector2i):
    if unit and unit.unit_owner == Unit.Owner.PLAYER:
        _select_unit(unit)
        return
    if map_pos not in reachable_cells:
        return
    await _move_unit(map_pos)

func _hover_select(map_pos: Vector2i):
    var move_path = _get_trimmed_path(map_pos)
    if not move_path:
        return
    var _type_hover: Highlighter.Type = Highlighter.Type.HOVER
    highlighter.clear_type(_type_hover)
    highlighter.highlight(reachable_cells, Highlighter.Type.MOVE)
    highlighter.highlight(move_path, _type_hover)

func _get_trimmed_path(map_pos: Vector2i) -> PackedVector2Array:
    if map_pos not in reachable_cells:
        return []
    var full_path: PackedVector2Array = pfs.calculate_path(
        selected_unit.grid_position, map_pos
    )
    return full_path.slice(1, selected_unit.stats.current_move_points + 1)
