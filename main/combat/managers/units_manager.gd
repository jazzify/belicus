class_name UnitsManager extends Node2D

@onready var player_units_container: Node = $PlayerUnits
@onready var ai_units_container: Node = $AIUnits
@onready var pfs: PathFindingSystem = $"../PathFindingSystem"
@onready var highlighter: Highlighter = $"../MapManager/Highlighter"

var selected_unit: Unit
var _occupied: Dictionary = {}

func get_unit_at_point(point: Vector2i) -> Unit:
    return _occupied.get(point, null)
    
func set_unit_at_point(unit: Unit):
    _occupied[unit.grid_position] = unit

func get_units_by_owner(ownr: Unit.Owner) -> Array[Unit]:
    var _units: Array[Unit] = []
    var container: Node2D = player_units_container
    if ownr == Unit.Owner.AI:
        container = ai_units_container
    for node in container.get_children():
        if node is Unit:
            _units.append(node)
    return _units

func show_movement_cells(unit: Unit):
    var _cells = pfs.get_cells_in_range(
        unit.grid_position,
        unit.stats.current_move_points + 1
    )
    highlighter.highlight(_cells, Highlighter.Type.MOVE)

func move_unit(unit: Unit, pos: Vector2i):
    var move_path = pfs.calculate_path(unit.grid_position, pos).slice(1)
    if move_path:
        _occupied.erase(unit.grid_position)
        highlighter.highlight(move_path, Highlighter.Type.MOVE)
        await unit.move_to(pfs.map_to_local(move_path))
        set_unit_at_point(unit)
