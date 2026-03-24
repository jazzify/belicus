extends MapLayerGenerator

func generate_map(map_width: int, map_height: int) -> void:
    var _map_terrain: Array[Vector2i]
    for x in map_width: for y in map_height: _map_terrain.append(Vector2i(x, y))
    set_cells_terrain_connect(_map_terrain, 0, 0, false)
