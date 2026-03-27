@abstract
class_name Unit extends CharacterBody2D

signal death(Unit)
signal selected(Unit)

enum Owner { PLAYER, AI }
enum Type { RIFLEMAN }

@export var unit_owner: Owner
var grid_position: Vector2i = Vector2i.ZERO:
    get: return path_finder.get_map_from_local(global_position)
        
# Resources
@export var stats: UnitStats
@export var inventory: UnitInventory
# Components
@export var sprite: Sprite2D
@export var animation_player: AnimationPlayer
@export var collision_shape: CollisionShape2D
# Systems
var path_finder: PathFindingSystem

var _frames_since_facing_update: int = 0
var _moved_this_frame: bool = false

func _ready() -> void:
    if stats:
        stats.initialize()
    if inventory:
        inventory.initialize()

@abstract
func take_damage(amount: float, _attacker: Unit = null)

func move(p_velocity: Vector2) -> void:
    velocity = lerp(velocity, p_velocity, 0.2)
    move_and_slide()
    _moved_this_frame = true

func update_facing() -> void:
    _frames_since_facing_update += 1
    if _frames_since_facing_update < 3:
        return
    face_dir(velocity.x)

func face_dir(dir: float) -> void:
    # ignore zero (no horizontal movement)
    var desired := signf(dir)
    if desired == 0.0:
        return
    # flip_h = true means facing left
    var should_flip := desired < 0.0
    if sprite.flip_h == should_flip:
        return
    sprite.flip_h = should_flip
    _frames_since_facing_update = 0

func kill():
    animation_player.play("die_right")
    await animation_player.animation_finished
    death.emit(self)
    queue_free()
