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

func _ready() -> void:
    EventBus.end_turn.connect(_on_end_turn)
    current_state = TurnState.NULL

func start_battle(scenario_data: Dictionary) -> void:
    spawner = BattleSpawner.new(pfs, scenario_data)
    ai_units = spawner.spawn_units(Unit.Owner.AI, Unit.Type.RIFLEMAN)
    player_units = spawner.spawn_units(Unit.Owner.PLAYER, Unit.Type.RIFLEMAN)
    ai_units.append_array(player_units)
    for unit in ai_units:
        units_manager.set_unit_at_point(unit)
    next_turn.emit(Unit.Owner.PLAYER)

func _on_end_combat(victory: bool) -> void:
    EventBus.combat_ended.emit(victory)

func _on_end_turn() -> void:
    print("End turn")

func _on_controller_hover(pos: Vector2):
    if !pfs.is_in_bounds(pos):
        return
    var map_pos: Vector2i = pfs.get_map_from_local(pos)
    match current_state:
        TurnState.SELECT:
            var move_path = pfs.calculate_path(
                selected_unit.grid_position,
                map_pos
            )
            move_path = move_path.slice(
                1,
                selected_unit.stats.current_move_points + 1
            )
            if move_path:
                var _type_move: Highlighter.Type = Highlighter.Type.HOVER
                highlighter.clear_by_type(_type_move)
                pfs.unblock_point(selected_unit.grid_position)
                highlighter.highlight(move_path, _type_move)
        _:
            highlighter.handle_hover(map_pos)

func _on_controller_click(pos: Vector2):
    var map_pos = pfs.get_map_from_local(pos)
    var unit: Unit = units_manager.get_unit_at_point(map_pos)
    match current_state:
        TurnState.NULL:
            _handle_null_state(unit)
        TurnState.SELECT:
            units_manager.move_unit(selected_unit, map_pos)
            _update_state(TurnState.NULL)

func _handle_null_state(unit: Unit):
    if not unit:
        _update_state(TurnState.NULL)
        highlighter.clear_all()
        return
    if unit.unit_owner == Unit.Owner.PLAYER:
        selected_unit = unit
        units_manager.show_movement_cells(unit)
        _update_state(TurnState.SELECT)

func _update_state(new_state: TurnState):
    if current_state == new_state:
        return
    current_state = new_state
