class_name ObstaclesGenerator extends TileMapLayer

# Noise configuration
const NOISE_FREQUENCY: float = 0.05
const NOISE_TYPE: FastNoiseLite.NoiseType = FastNoiseLite.TYPE_SIMPLEX
const NOISE_FRACTAL: FastNoiseLite.FractalType = FastNoiseLite.FRACTAL_RIDGED
const NOISE_FRACTAL_OCTAVES: int = 2
const NOISE_FRACTAL_LACUNARITY: float = -1.45
# Map layout
const NOISE_THRESHOLD: float = 0.1
const BASE_SIZE_TILES: Vector2i = Vector2i(4, 4)

func generate_map(
    map_width: int,
    map_height: int,
    objectives: Dictionary
) -> void:
    var _noise_data: Dictionary = NoiseMapGenerator.new(
        NOISE_TYPE,
        NOISE_FREQUENCY,
        NOISE_FRACTAL,
        NOISE_FRACTAL_OCTAVES,
        NOISE_FRACTAL_LACUNARITY
    ).generate_noise_data(map_width, map_height)
    var _occupied_cells: Dictionary = _collect_occupied_cells(objectives)
    var _obstacles: Array[Vector2i] = _populate(
        _noise_data,
        _occupied_cells
    )
    set_cells_terrain_connect(_obstacles, 0, false)

func _collect_occupied_cells(objectives: Dictionary) -> Dictionary:
    var occupied := {}
    for objective in objectives.values():
        var _all_tiles = []
        for tiles in objective.used_tiles:
            _all_tiles += tiles
        _mark_used_tiles(_all_tiles, occupied)
        _mark_used_tiles_nested(objective.paths, occupied)
    return occupied

func _mark_used_tiles(used_tiles: Array, occupied: Dictionary) -> void:
    for tile in used_tiles:
        occupied[Vector2i(tile)] = true

func _mark_used_tiles_nested(container: Array, occupied: Dictionary) -> void:
    for element in container:
        for tile in element:
            occupied[Vector2i(tile)] = true

func _populate(
    noise_data: Dictionary,
    occupied_cells: Dictionary
) -> Array[Vector2i]:
    var _coords: Array[Vector2i] = []
    for pos in noise_data:
        if noise_data[pos] > NOISE_THRESHOLD: continue
        elif occupied_cells.has(Vector2i(pos)): continue
        _coords.append(Vector2i(pos))
    return _coords
