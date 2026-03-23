class_name PoissonDiskSampling extends RefCounted

@export var base_min_distance: float = 4.4
@export var min_distance: float = 4.4  # Minimum distance between points
@export var max_attempts: int = 30  # Attempts before rejecting a point

var _terrain_tiles: Array[Vector2i] = []
var _points: Array[Vector2i] = []

func _init(terrain_tiles: Array[Vector2i]):
    _terrain_tiles = terrain_tiles
    
func generate_points(
    room_width: int,
    room_height: int,
):
    var grid_cell_size: float = min_distance / sqrt(2.0)
    var grid: Array[int] = []
    var active_list: Array[Vector2i] = []

    for i in range(room_width * room_height):
        grid.append(-1)

    var initial_point = _terrain_tiles.pick_random()
    _points.append(initial_point)
    active_list.append(initial_point)

    var grid_x = int(ceil(initial_point.x))
    var grid_y = int(ceil(initial_point.y))
    grid[grid_x + grid_y * room_width] = 0
    
    # TODO: Sometimes first node is too isolated
        # and the map ends up without nodes
    # Generate points using Poisson Disk Sampling
    while active_list.size() > 0:
        var random_index = randi() % active_list.size()
        var point = active_list[random_index]
        var found = false
        for i in range(max_attempts):
            var angle = randf() * TAU
            var radius = min_distance + randf() * min_distance
            var new_point = point + Vector2i(Vector2(cos(angle), sin(angle)) * radius)
            
            # Check if point is within bounds and on terrain
            if new_point.x < 0 or new_point.x >= room_width or new_point.y < 0 or new_point.y >= room_height:
                continue
            # Check if point is on terrain
            if not _terrain_tiles.has(new_point):
                continue
            # Check if point is far enough from other points
            if _is_valid_point(new_point, grid, grid_cell_size, room_width, room_height):
                _points.append(new_point)
                active_list.append(new_point)
                var gx = int(new_point.x / grid_cell_size)
                var gy = int(new_point.y / grid_cell_size)
                grid[gx + gy * room_width] = _points.size() - 1
                found = true
                break
        if not found:
            active_list.remove_at(random_index)
    return _points

func _is_valid_point(point: Vector2i, grid: Array, cell_size: float, grid_width: int, grid_height: int) -> bool:
    var grid_x = int(point.x / cell_size)
    var grid_y = int(point.y / cell_size)
    
    # Check neighboring cells
    var search_start_x = max(0, grid_x - 2)
    var search_end_x = min(grid_width - 1, grid_x + 2)
    var search_start_y = max(0, grid_y - 2)
    var search_end_y = min(grid_height - 1, grid_y + 2)
    
    for y in range(search_start_y, search_end_y + 1):
        for x in range(search_start_x, search_end_x + 1):
            var index = grid[x + y * grid_width]
            if index != -1:
                var other_point = _points[index]
                if point.distance_to(other_point) < min_distance:
                    return false
    return true
