class_name BattleSpawner extends Object

const UnitBasic: PackedScene = preload("res://main/combat/entities/units/classes/basic/basic_unit.tscn")

enum UnitGroup { PLAYER, AI }

const UNIT_GROUP_SETTINGS: Dictionary = {
    UnitGroup.PLAYER: { "layer": 2, "mask": 3, "group": "player" },
    UnitGroup.AI: { "layer": 3, "mask": 2, "group": "ai" },
}

var astar_grid: AStarGrid2D

func _init(_astar_grid: AStarGrid2D) -> void:
    astar_grid = _astar_grid

func spawn_units(
    count: int,
    unit_group: UnitGroup,
    container: Node,
    spawn_points: Array,
):
    spawn_points.shuffle()
    for i in min(count, spawn_points.size()):
        spawn_unit(unit_group, container, spawn_points[i])

func spawn_unit(unit_group: UnitGroup, container: Node, spawn_point: Vector2) -> Unit:
    var settings: Dictionary = UNIT_GROUP_SETTINGS[unit_group]
    var unit: Unit = UnitBasic.instantiate()
    unit.global_position = spawn_point
    unit.astar_grid = astar_grid
    unit.set_collision_layer_value(settings.layer, true)
    unit.set_collision_mask_value(settings.mask, true)
    unit.add_to_group(settings.group)
    container.add_child(unit)
    return unit
