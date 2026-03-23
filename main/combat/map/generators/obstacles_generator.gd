class_name ObstaclesGenerator extends TileMapLayer

# Noise configuration
const TERRAIN_NOISE_THRESHOLD: float = 0.1
const NOISE_FREQUENCY: float = 0.05
const NOISE_TYPE: FastNoiseLite.NoiseType = FastNoiseLite.TYPE_SIMPLEX
const NOISE_FRACTAL: FastNoiseLite.FractalType = FastNoiseLite.FRACTAL_RIDGED
const NOISE_FRACTAL_OCTAVES: int = 2
const NOISE_FRACTAL_LACUNARITY: float = -1.45

# Map layout
const BASE_SIZE_TILES: Vector2i = Vector2i(4, 4)

func generate_map(map_width: int, map_height: int, objectives: Dictionary) -> void:
    var noise_data := _generate_noise(map_width, map_height)
    var occupied_cells := _collect_occupied_cells(objectives)
    var terrain_coords := _filter_terrain_coords(noise_data, occupied_cells)
    set_cells_terrain_connect(terrain_coords, 0, false)

func _generate_noise(map_width: int, map_height: int) -> Dictionary:
    return NoiseMapGenerator.new(
        NOISE_TYPE,
        NOISE_FREQUENCY,
        NOISE_FRACTAL,
        NOISE_FRACTAL_OCTAVES,
        NOISE_FRACTAL_LACUNARITY
    ).generate_noise_data(map_width, map_height)

func _collect_occupied_cells(objectives: Dictionary) -> Dictionary:
    var occupied := {}
    for objective in objectives.values():
        _mark_positions(objective.get("positions", []), occupied)
        _mark_paths(objective.get("paths", []), occupied)
    return occupied

func _mark_positions(positions: Array, occupied: Dictionary) -> void:
    for pos in positions:
        for dx in range(BASE_SIZE_TILES.x):
            for dy in range(BASE_SIZE_TILES.y):
                occupied[Vector2i(int(pos.x) + dx, int(pos.y) + dy)] = true

func _mark_paths(paths: Array, occupied: Dictionary) -> void:
    for path in paths:
        for cell in path:
            occupied[Vector2i(cell)] = true

func _filter_terrain_coords(noise_data: Dictionary, occupied_cells: Dictionary) -> Array[Vector2i]:
    var coords: Array[Vector2i] = []
    for pos in noise_data:
        if noise_data[pos] < TERRAIN_NOISE_THRESHOLD and not occupied_cells.has(Vector2i(pos)):
            coords.append(Vector2i(pos))
    return coords
