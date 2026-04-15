@abstract
class_name Unit extends CharacterBody2D

signal death(Unit)

enum Owner { PLAYER, AI }
enum Type { RIFLEMAN }

@export var unit_owner: Owner
var grid_position: Vector2i = Vector2i.ZERO:
    get: return pfs.get_map_from_local(global_position)
        
# Resources
var stats: UnitStats
var inventory: UnitInventory
# Components
@export var sprite: Sprite2D
@export var animation_player: AnimationPlayer
@export var collision_shape: CollisionShape2D
# Systems
var pfs: PathFindingSystem

func _ready() -> void:
    pfs.block_point(grid_position)
    setup_components()

@abstract
func setup_components()

@abstract
func take_damage(amount: float, _attacker: Unit = null)

func move_to(path: Array[Vector2]) -> void:
    pfs.unblock_point(grid_position)
    for point in path:
        animation_player.play("run_right")
        face_dir(point - global_position)
        var tween = create_tween()
        var duration = global_position.distance_to(point) / stats.base_speed
        tween.set_trans(Tween.TRANS_SINE)
        tween.set_ease(Tween.EASE_IN_OUT)
        tween.tween_property(self, "global_position", point, duration)
        await tween.finished
        stats.current_move_points -= 1
    pfs.block_point(grid_position)
    animation_player.play("idle_down")
    
func get_reachable_cells() -> Array[Vector2i]:
    return pfs.get_cells_in_range(
        grid_position,
        stats.current_move_points + 1
    )

func face_dir(dir: Vector2) -> void:
    if abs(dir.x) < 0.01:
        return
    sprite.flip_h = dir.x < 0

func kill():
    animation_player.play("die_right")
    await animation_player.animation_finished
    death.emit(self)
    queue_free()
