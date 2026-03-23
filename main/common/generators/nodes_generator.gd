class_name NodesGenerator extends Object

const SceneGameNode = preload("res://main/tactical/nodes/resource_node.tscn")

func generate_nodes(
    tile_size: int,
    map_width: int,
    map_height: int,
    terrain_coords: Array[Vector2i],
    parent_node: Node
) -> void:
    var _disk_sampling = PoissonDiskSampling.new(terrain_coords)
    var _points: Array[Vector2i] = _disk_sampling.generate_points(map_width, map_height)
    
    for _point in _points:
        var _node_weight: int = ceili(float(_point.y) / map_height * 100)
        var _world_pos: Vector2 = Vector2(_point.x * tile_size, _point.y * tile_size)
        var _tile_offset: Vector2 = Vector2(tile_size/2.0, tile_size/2.0)
        var _animation_name = ["gun", "tech", "gold"].pick_random()

        var game_node: GameNode = SceneGameNode.instantiate()
        game_node.animation_name = _animation_name
        game_node.node_name = _animation_name
        game_node.difficulty = _node_weight
        game_node.faction = GameNode.Factions.AI
        game_node.position = _world_pos + _tile_offset
        parent_node.add_child(game_node)
