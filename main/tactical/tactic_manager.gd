class_name TacticManager extends Node2D

@export var tile_size: int = 16
@export var map_width_mult: float = 1.0
@export var map_height_mult: float = 2.0

@onready var water_layer: WaterMapLayer = $WaterLayer
@onready var terrain_layer: TerrainMapLayer = $TerrainLayer
@onready var nodes_container: Node2D = $NodesContainer

func _ready() -> void:
    var viewport: Rect2 = get_window().get_viewport().get_visible_rect()
    var map_width: int = ceili(viewport.size.x / tile_size * map_width_mult)
    var map_height: int = ceili(viewport.size.y / tile_size * map_height_mult)
    # Generate each layer - order matters!
    water_layer.generate_map(map_width, map_height)
    terrain_layer.generate_map(map_width, map_height)
    # Generate GameNodes
    var _nodes_generator = NodesGenerator.new()
    _nodes_generator.generate_nodes(
        tile_size,
        map_width,
        map_height, 
        terrain_layer.get_used_cells(),
        nodes_container
    )
