@abstract
class_name Unit extends CharacterBody2D

signal death(Unit)

# Resources
@export var stats: UnitStats
@export var inventory: UnitInventory
@export var movement: UnitMovement

# Components
@export var sprite: Sprite2D
@export var animation_player: AnimationPlayer
@export var collision_shape: CollisionShape2D
var astar_grid: AStarGrid2D

var _frames_since_facing_update: int = 0
var _moved_this_frame: bool = false

func _ready() -> void:
    if stats:
        stats.initialize()
    if inventory:
        inventory.initialize()

func move(p_velocity: Vector2) -> void:
    velocity = lerp(velocity, p_velocity, 0.2)
    move_and_slide()
    _moved_this_frame = true

func update_facing() -> void:
    _frames_since_facing_update += 1
    if _frames_since_facing_update > 3:
        face_dir(velocity.x)

func face_dir(dir: float) -> void:
    if dir > 0.0 and sprite.scale.x < 0.0:
        sprite.scale.x = 1.0
        _frames_since_facing_update = 0
    if dir < 0.0 and sprite.scale.x > 0.0:
        sprite.scale.x = -1.0
        _frames_since_facing_update = 0

func take_damage(amount: float, _attacker: Unit = null):
    # TODO: Add armor to inventory and here
    stats.health = stats.health - amount
    if stats.health <= 0:
        kill()

func kill():
    animation_player.play("die_right")
    await animation_player.animation_finished
    death.emit(self)
    queue_free()
