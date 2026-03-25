class_name BattleSpawner extends Object

const SCENES: Dictionary = {
    UnitType.RIFLEMAN: preload(
        "res://main/combat/entities/units/classes/rifleman/rifleman.tscn"
    )
}

const UNIT_TYPE_SETTINGS: Dictionary = {
    UnitType.RIFLEMAN: { "tiles_needed": 1 }
}

const UNIT_OWNER_SETTINGS: Dictionary = {
    UnitOwner.PLAYER: { "layer": 2, "mask": 3, "group": "player" },
    UnitOwner.AI: { "layer": 3, "mask": 2, "group": "ai" },
}

enum UnitOwner { PLAYER, AI }
enum UnitType { RIFLEMAN }

const DEFAULT_SPAWN_COUNT: int = 9

var astar_grid: AStarGrid2D
var base_layer: TileMapLayer
var owner_data: Dictionary

func _init(
    _astar_grid: AStarGrid2D,
    _base_layer: TileMapLayer,
    _scenario_data: Dictionary,
) -> void:
    astar_grid = _astar_grid
    base_layer = _base_layer
    owner_data = {
        UnitOwner.PLAYER: {
            "container": _scenario_data.player.container,
            "spawn_points": _scenario_data.player.spawn_points,
        },
        UnitOwner.AI: {
            "container": _scenario_data.ai.container,
            "spawn_points": _scenario_data.ai.spawn_points,
        },
    }

func spawn_units(
    unit_owner: UnitOwner,
    unit_type: UnitType,
    count: int = DEFAULT_SPAWN_COUNT,
) -> void:
    var spawn_points: Array = owner_data[unit_owner].spawn_points
    var tiles_needed: int = UNIT_TYPE_SETTINGS[unit_type].tiles_needed
    for i in count:
        var pos := _get_spawn_position(spawn_points, tiles_needed)
        spawn_unit(SCENES[unit_type], unit_owner, pos)

func spawn_unit(unit_scene: PackedScene, unit_owner: UnitOwner, position: Vector2) -> Unit:
    var static_cfg: Dictionary  = UNIT_OWNER_SETTINGS[unit_owner]
    var runtime_cfg: Dictionary = owner_data[unit_owner]
    # Unit creation
    var unit: Unit = unit_scene.instantiate()
    unit.global_position = position
    unit.astar_grid       = astar_grid
    unit.set_collision_layer_value(static_cfg.layer, true)
    unit.set_collision_mask_value(static_cfg.mask,   true)
    unit.add_to_group(static_cfg.group)
    runtime_cfg.container.add_child(unit)
    # Mark the tile as solid so future spawn lookups skip it
    astar_grid.set_point_solid(base_layer.local_to_map(position))
    return unit

func _get_spawn_position(spawn_points: Array, tiles_needed: int) -> Vector2:
    # TODO: Only single-tile placement is supported right now.
    # Multi-tile types will need a contiguous-block search here.
    if tiles_needed == 1:
        for point: Vector2 in spawn_points:
            if not astar_grid.is_point_solid(base_layer.local_to_map(point)):
                return point

    # Fallback: return first point if no free tile found
    return spawn_points[0]
