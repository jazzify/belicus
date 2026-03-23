class_name UnitMovement
extends Resource

var base_speed: float = 80.0
var waypoint_tolerance: float = 2.0

var current_path: Array[Vector2] = []
var current_waypoint_index: int = 0
var unit: Unit


func request_path_to(target_global_pos: Vector2) -> bool:
	if not unit.battle_manager:
		push_error("No battle_manager reference")
		return false
	
	var path_local: Array = unit.battle_manager.get_path_towards(
		unit.global_position,
		target_global_pos
	)
	if path_local.is_empty():
		return false
	current_path.clear()
	for point in path_local:
		current_path.append(unit.battle_manager.to_global(point))

	current_waypoint_index = 1
	return true

func follow_path() -> bool:
	if current_path.is_empty():
		return false
		
	if current_waypoint_index >= current_path.size():
		current_path.clear()
		return false
	
	var target_waypoint := current_path[current_waypoint_index]
	var distance = unit.global_position.distance_to(target_waypoint)
	
	# Check if reached waypoint
	if distance < waypoint_tolerance:
		current_waypoint_index += 1
		# If that was the last waypoint, stop
		if current_waypoint_index >= current_path.size():
			current_path.clear()
			unit.velocity = Vector2.ZERO  # Stop movement
			return false
		# Update to next waypoint
		target_waypoint = current_path[current_waypoint_index]
		distance = unit.global_position.distance_to(target_waypoint)
	
	# Slow down as we approach the waypoint
	var speed_multiplier = min(1.0, distance / waypoint_tolerance)
	move_towards(target_waypoint, speed_multiplier)
	return true

## Override this in subclasses for different movement behaviors
func move_towards(target_pos: Vector2, speed_multiplier: float = 1.0):
	var direction = unit.global_position.direction_to(target_pos)
	var speed = get_movement_speed() * speed_multiplier
	var desired_velocity = direction * speed
	unit.move(desired_velocity)
	unit.update_facing()

## Override this to modify speed based on conditions
func get_movement_speed() -> float:
	return base_speed
