class_name UnitStats extends Resource

enum Type { COMMON, SPECIAL, ELITE }

const TYPE_COLORS: Dictionary = {
    Type.COMMON: Color("0b493aff"),
    Type.SPECIAL: Color("00445eff"),
    Type.ELITE: Color("53008fff"),
}

@export_category("Data")
@export var type: Type
@export var gold_cost: int = 0
@export var max_health: float = 100.0
@export var health: float = 0.0
@export var base_speed: float = 80.0
@export var max_move_points: int = 12
@export var current_move_points: int = 6

func initialize():
    health = max_health
