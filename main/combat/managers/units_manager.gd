class_name UnitsManager extends Node2D

@onready var player_units_container: Node = $PlayerUnits
@onready var ai_units_container: Node = $AIUnits

var _occupied: Dictionary = {}

func get_unit_at_point(point: Vector2i) -> Unit:
    return _occupied.get(point, null)
    
func set_unit_at_point(point: Vector2i, unit: Unit) -> void:
    # TODO: remove 'erase' logic from here
    _occupied.erase(unit.grid_position)
    _occupied[point] = unit

func get_units_by_owner(ownr: Unit.Owner) -> Array[Unit]:
    var _units: Array[Unit] = []
    var container: Node2D = player_units_container
    if ownr == Unit.Owner.AI:
        container = ai_units_container
    for node in container.get_children():
        if node is Unit:
            _units.append(node)
    return _units
