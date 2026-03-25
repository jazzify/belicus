class_name BattleSpawner extends Object

const rifle_man: PackedScene = preload(
    "res://main/combat/entities/units/classes/rifleman/rifleman.tscn"
)
const UNIT_TYPE_SETTINGS: Dictionary = {
    UnitType.RIFLEMAN: {"tiles_needed": 1}
}

enum UnitOwner { PLAYER, AI }
enum UnitType { RIFLEMAN }

var astar_grid: AStarGrid2D
var base_layer: TileMapLayer
var unit_settings: Dictionary

func _init(
    _astar_grid: AStarGrid2D,
    _base_layer: TileMapLayer,
    _scenario_data: Dictionary,
) -> void:
    astar_grid = _astar_grid
    base_layer = _base_layer
    unit_settings = {
        UnitOwner.PLAYER: {
            "layer": 2,
            "mask": 3,
            "group": "player",
            "container": _scenario_data.player.container,
            "spawn_points": _scenario_data.player.spawn_points
        },
        UnitOwner.AI: {
            "layer": 3,
            "mask": 2,
            "group": "ai",
            "container": _scenario_data.ai.container,
            "spawn_points": _scenario_data.ai.spawn_points
        },
    }

func spawn_units(
    unit_owner: UnitOwner,
    unit_type: UnitType,
):
    var unit: PackedScene
    if unit_type == UnitType.RIFLEMAN:
        unit = rifle_man

    var owner_settings: Dictionary = unit_settings[unit_owner]
    var type_settings: Dictionary = UNIT_TYPE_SETTINGS[unit_type]
    for i in range(9):
        var pos: Vector2 = _get_spawn_position(
            owner_settings.spawn_points,
            type_settings.tiles_needed
        )
        spawn_unit(
            unit,
            unit_owner,
            pos,
        )

func spawn_unit(
    unit_scene: PackedScene,
    unit_owner: UnitOwner,
    position: Vector2,
) -> Unit:
    var settings: Dictionary = unit_settings[unit_owner]
    var unit: Unit = unit_scene.instantiate()
    unit.global_position = position
    unit.astar_grid = astar_grid
    unit.set_collision_layer_value(settings.layer, true)
    unit.set_collision_mask_value(settings.mask, true)
    unit.add_to_group(settings.group)
    settings.container.add_child(unit)
    astar_grid.set_point_solid(base_layer.local_to_map(position))    
    return unit

func _get_spawn_position(spawn_points, tiles_needed) -> Vector2:
    if tiles_needed == 1:
        for point in spawn_points:
            var map_point = base_layer.local_to_map(point)
            if astar_grid.is_point_solid(map_point):
                continue
            else:
                return point
    return spawn_points[0]
    
func _validate_spawn_points(
    spawn_points: Array,
    unit_type: UnitType
):
    var settings: Dictionary = UNIT_TYPE_SETTINGS[unit_type]
    if len(spawn_points) < settings.tiles_needed:
        push_error("No space available to spawn unit ", unit_type)
    return
