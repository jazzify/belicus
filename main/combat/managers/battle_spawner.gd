class_name BattleSpawner extends Object

const SCENES: Dictionary = {
    Unit.Type.RIFLEMAN: preload(
        "res://main/combat/entities/units/classes/rifleman/rifleman.tscn"
    )
}

const UNIT_TYPE_SETTINGS: Dictionary = {
    Unit.Type.RIFLEMAN: { "tiles_needed": 1 }
}

const UNIT_OWNER_SETTINGS: Dictionary = {
    Unit.Owner.PLAYER: { "layer": 2, "mask": 3, "group": "player" },
    Unit.Owner.AI: { "layer": 3, "mask": 2, "group": "ai" },
}

const DEFAULT_SPAWN_COUNT: int = 9

var path_finding: PathFindingSystem
var owner_data: Dictionary

func _init(
    _path_finding: PathFindingSystem,
    _scenario_data: Dictionary,
) -> void:
    path_finding = _path_finding
    owner_data = {
        Unit.Owner.PLAYER: {
            "container": _scenario_data.player.container,
            "spawn_points": _scenario_data.player.spawn_points,
        },
        Unit.Owner.AI: {
            "container": _scenario_data.ai.container,
            "spawn_points": _scenario_data.ai.spawn_points,
        },
    }

func spawn_units(
    unit_owner: Unit.Owner,
    unit_type: Unit.Type,
    count: int = DEFAULT_SPAWN_COUNT,
) -> Array[Unit]:
    var spawn_points: Array = owner_data[unit_owner].spawn_points
    var tiles_needed: int = UNIT_TYPE_SETTINGS[unit_type].tiles_needed
    var spawned_units: Array[Unit] = []
    for i in count:
        var pos := _get_spawn_position(spawn_points, tiles_needed)
        spawned_units.append(
            spawn_unit(SCENES[unit_type], unit_owner, pos)
        )
    return spawned_units

func spawn_unit(
    unit_scene: PackedScene,
    unit_owner: Unit.Owner,
    position: Vector2
) -> Unit:
    var static_cfg: Dictionary = UNIT_OWNER_SETTINGS[unit_owner]
    var runtime_cfg: Dictionary = owner_data[unit_owner]
    # Unit creation
    var unit: Unit = unit_scene.instantiate()
    unit.unit_owner = unit_owner
    unit.global_position = position
    unit.path_finder = path_finding
    unit.set_collision_layer_value(static_cfg.layer, true)
    unit.set_collision_mask_value(static_cfg.mask, true)
    unit.add_to_group(static_cfg.group)
    runtime_cfg.container.add_child(unit)
    path_finding.block_point(position)
    return unit

func _get_spawn_position(spawn_points: Array, tiles_needed: int) -> Vector2:
    # TODO: Only single-tile placement is supported right now.
    # Multi-tile types will need a contiguous-block search here.
    if tiles_needed == 1:
        for point: Vector2 in spawn_points:
            if not path_finding.is_point_solid(point):
                return point

    # Fallback: return first point if no free tile found
    return spawn_points[0]
