class_name UnitStats extends Resource

enum Type { COMMON, SPECIAL, ELITE }

const TYPE_MAPPINGS: Dictionary[Type, Dictionary] = {
    Type.COMMON: {
        "color": Color("0b493aff"),
        "base_health": 80.0
    },
    Type.SPECIAL: {
        "color": Color("00445eff"),
        "base_health": 120.0
    },
    Type.ELITE: {
        "color": Color("53008fff"),
        "base_health": 160.0
    },
}

var type: Type
var gold_cost: int
var max_health: float
var health: float
var base_speed: float
var max_move_points: int
var current_move_points: int

func _init(
    _type: Type = Type.COMMON,
    _gold_cost: int = 0,
    _base_speed: float = 80.0,
    _max_move_points: int = 12,
    _current_move_points: int = 6
) -> void:
    type = _type
    gold_cost = _gold_cost
    base_speed = _base_speed
    max_move_points = _max_move_points
    current_move_points = _current_move_points
    max_health = _setup_max_health()
    health = max_health
    
func _setup_max_health():
    var _base_max_hp = TYPE_MAPPINGS[type]["base_health"]
    # TODO: do something
    return _base_max_hp
