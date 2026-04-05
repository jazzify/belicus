class_name MapManager extends Node2D

@onready var water_layer: WaterMapLayer = $Water
@onready var base_layer: TileMapLayer = $Base
@onready var objectives_layer: ObjectivesGenerator = $Objectives
@onready var obstacles_layer: ObstaclesGenerator = $Obstacles


func generate_map(map_width: int, map_height: int) -> GeneratedMap:
    # Water is decorative and covers a larger area than the playfield
    water_layer.generate_map(map_width * 3, map_height * 4)
    # Objectives must come before obstacles so the obstacle generator
    # can read the occupied footprints and leave them clear
    base_layer.generate_map(map_width, map_height)
    objectives_layer.generate_map(map_width, map_height)
    obstacles_layer.generate_map(
        map_width,
        map_height, 
        objectives_layer.get_objectives()
    )
    return _get_generated_map()

func _get_generated_map() -> GeneratedMap:
    var map = GeneratedMap.new()
    map.base_layer = base_layer
    map.objectives = objectives_layer.get_used_cells()
    map.obstacles = obstacles_layer.get_used_cells()
    return map
