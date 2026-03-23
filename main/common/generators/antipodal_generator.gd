class_name AntipodalGenerator extends RefCounted

const CANDIDATE_SAMPLES: int = 8

var map_width: int
var map_height: int
var map_center: Vector2i
var base_size: Vector2i

func _init(
    _map_width: int,
    _map_height: int,
    _base_size: Vector2i,
) -> void:
    base_size = _base_size
    map_width = _map_width
    map_height = _map_height
    map_center = Vector2i(floori(_map_width / 2.0),floori(_map_height / 2.0))

func generate_best_pair() -> Array[Vector2i]:
    var _best_pair: Array[Vector2i] = []
    var _candidates_a: Array[Vector2i] = _sample_edge_zone(true)
    var _candidates_b: Array[Vector2i] = _sample_edge_zone(false)
    var _best_score: float = -1.0
    for _cand_a in _candidates_a:
        for _cand_b in _candidates_b:
            var _score: float = _score_pair(_cand_a, _cand_b)
            if _score > _best_score:
                _best_score = _score
                _best_pair = [_cand_a, _cand_b]
    return _best_pair

func _sample_edge_zone(top_left: bool) -> Array[Vector2i]:
    var _candidates: Array[Vector2i] = []
    var _zone_x = floori(map_width / 3.0)
    var _zone_y = floori(map_height / 3.0)
    for x in range(map_width - base_size.x + 1):
        for y in range(map_height - base_size.y + 1):
            var _in_edge: bool
            if top_left:
                _in_edge = x < _zone_x and y < _zone_y
            else:
                _in_edge = x >= map_width - _zone_x - base_size.x \
                       and y >= map_height - _zone_y - base_size.y
            if _in_edge:
                _candidates.append(Vector2i(x, y))
    _candidates.shuffle()
    return _candidates.slice(0, CANDIDATE_SAMPLES)

func _score_pair(a: Vector2i, b: Vector2i) -> float:
    return (
        a.distance_to(b) +
        a.distance_to(map_center) +
        map_center.distance_to(b)
    )
