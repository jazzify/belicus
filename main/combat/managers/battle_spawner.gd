class_name BattleSpawner extends Object

var ai_spawns: Array[Vector2i]
var player_spawns: Array[Vector2i]

enum UnitGroup {
    PLAYER,
    AI
}

const UnitBasic: PackedScene = preload("res://main/combat/entities/units/classes/basic/basic_unit.tscn")

func spawn_unit(
    unit_group: UnitGroup,
    container_node: Node,
    spawn_point: Vector2
) -> Unit:
    match unit_group:
        UnitGroup.PLAYER:
            var unit_settings = {
                "container_node": container_node,
                "spawn_point": spawn_point,
                "layer": 2,
                "mask": 3,
                "group": "player"
            }
            return _spawn_unit(unit_settings)
        UnitGroup.AI:
            var unit_settings = {
                "container_node": container_node,
                "spawn_point": spawn_point,
                "layer": 3,
                "mask": 2,
                "group": "ai"
            }
            return _spawn_unit(unit_settings)
    return null

func _spawn_unit(unit_settings) -> Unit:
    var unit: Unit
    unit = UnitBasic.instantiate()
    unit.set_collision_layer_value(unit_settings.layer, true)
    unit.set_collision_mask_value(unit_settings.mask, true)
    unit.global_position = unit_settings.spawn_point
    unit.add_to_group(unit_settings.group)
    unit_settings.container_node.add_child(unit)
    return unit
