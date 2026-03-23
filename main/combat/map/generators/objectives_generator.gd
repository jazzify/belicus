class_name ObjectivesGenerator extends MapLayerGenerator

const BASE_SIZE: Vector2i = Vector2i(4, 4)
const TILE_SIZE: int = 16
const DEFAULT_PATH_COUNT: int = 6

var bases: Dictionary[String, Array] = {
    "positions": [],
    "paths": []
}

func get_objectives() -> Dictionary[String, Dictionary]:
    return {
        "bases": bases
    }

func generate_map(map_width: int, map_height: int, path_count: int = DEFAULT_PATH_COUNT) -> void:
    _generate_bases(map_width, map_height, path_count)

func _generate_bases(map_width: int, map_height: int, path_count: int) -> void:
    var pair := AntipodalGenerator.new(map_width, map_height, BASE_SIZE).generate_best_pair()
    var paths := PathsGenerator.new(map_width, map_height).generate_walkable_paths(
        pair[0], pair[1], path_count
    )
    var all_paths = []
    for path in paths:
        all_paths.append_array(path)

    set_cells_terrain_connect(all_paths, 0, 0, false)
    set_cell(pair[0], 0, Vector2i(0, 0))
    set_cell(pair[1], 0, Vector2i(0, 0))
    bases.positions = pair
    bases.paths = paths
