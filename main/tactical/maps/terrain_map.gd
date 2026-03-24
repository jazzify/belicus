class_name TerrainMapLayer extends MapLayerGenerator

const TERRAIN_BEACH = 0
const TERRAIN_NOISE = -0.05
const NOISE_FREQUENCY = 0.12
const NOISE_TYPE = FastNoiseLite.TYPE_SIMPLEX

func generate_map(map_width: int, map_height: int) -> void:
    var noise_data = NoiseMapGenerator.new(
        NOISE_TYPE, NOISE_FREQUENCY
    ).generate_noise_data(
        map_width,
        map_height
    )
    var terrain_coords: Array[Vector2i] = []
    for pos in noise_data:
        if noise_data[pos] < TERRAIN_NOISE:
            terrain_coords.append(Vector2i(pos))
    set_cells_terrain_connect(terrain_coords, 0, TERRAIN_BEACH)
