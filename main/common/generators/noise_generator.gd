class_name NoiseMapGenerator extends RefCounted

var _noise: FastNoiseLite
var _noise_data: Dictionary

func _init(
    _type: FastNoiseLite.NoiseType,
    _freq: float,
    _fractal_type: FastNoiseLite.FractalType = FastNoiseLite.FRACTAL_NONE,
    _fractal_octaves: int = 0,
    _fractal_lacunarity: float = 0.0
):
    _noise = FastNoiseLite.new()
    _noise.seed = randi()
    _noise.frequency = _freq
    _noise.noise_type = _type
    _noise.fractal_type = _fractal_type
    _noise.fractal_octaves = _fractal_octaves
    _noise.fractal_lacunarity = _fractal_lacunarity
    _noise.fractal_weighted_strength = 1.0

func generate_noise_data(width: int, height: int):
    _noise_data.clear()
    for x in width:
        for y in height:
            _noise_data[Vector2(x, y)] = _noise.get_noise_2d(x, y)
    return _noise_data
