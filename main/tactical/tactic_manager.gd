class_name TacticManager extends Node2D

@export var map_width_mult: float = 1.0
@export var map_height_mult: float = 2.0

@onready var water_layer: WaterMapLayer = $WaterLayer
@onready var terrain_layer: TerrainMapLayer = $TerrainLayer
@onready var nodes_container: Node2D = $NodesContainer

func _ready() -> void:
    var map_width: int = ceili(
        GameState.settings.tile_map_size.x * map_width_mult
    )
    var map_height: int = ceili(
        GameState.settings.tile_map_size.y * map_height_mult
    )
    # Generate each layer - order matters!
    water_layer.generate_map(map_width, map_height)
    terrain_layer.generate_map(map_width, map_height)
    # Generate GameNodes
    var _nodes_generator = NodesGenerator.new()
    _nodes_generator.generate_nodes(
        GameState.settings.TILE_SIZE,
        map_width,
        map_height, 
        terrain_layer.get_used_cells(),
        nodes_container
    )
