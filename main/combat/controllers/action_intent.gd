class_name ActionIntent
extends RefCounted

enum Type { MOVE, ATTACK, USE_ABILITY, END_TURN }

var type: Type
var acting_unit: Unit
var target_cell: Vector2i
var target_unit: Unit
#var ability: Ability
