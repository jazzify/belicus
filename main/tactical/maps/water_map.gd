class_name WaterMapLayer extends MapLayerGenerator

const NOISE_FREQUENCY = 0.03
const NOISE_TYPE = FastNoiseLite.TYPE_SIMPLEX_SMOOTH

func generate_map(map_width: int, map_height: int) -> void:
    var noise_data = NoiseMapGenerator.new(
        NOISE_TYPE, NOISE_FREQUENCY
    ).generate_noise_data(
        map_width,
        map_height
    )
    for noise in noise_data:
        if noise_data[noise] < -0.35:
            _set_tile(noise,Vector2i(3,0))
        elif noise_data[noise] < 0.4:
            _set_tile(noise,Vector2i(2,0))
        elif noise_data[noise] < 0.6:
            _set_tile(noise,Vector2i(1,0))
        else:
            _set_tile(noise,Vector2i(0,0))
    noise_data.clear()

func _set_tile(coords: Vector2i, tile: Vector2i):
    set_cell(coords, 0, tile)
