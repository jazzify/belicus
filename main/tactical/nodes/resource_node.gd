class_name GameNode extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_area: Area2D = $Area2D

@export var faction: Factions
@export var difficulty: float
@export var node_name: String
@export var animation_name: String

enum Factions {
    PLAYER,
    AI
}

func _ready() -> void:
    sprite.play(animation_name)
    collision_area.input_pickable = true
    collision_area.mouse_entered.connect(_on_mouse_entered)
    collision_area.mouse_exited.connect(_on_mouse_exited)
    collision_area.input_event.connect(_on_input_event)

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
    if event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
            EventBus.node_selected.emit(self)

func _on_mouse_entered() -> void:
    Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
    EventBus.node_hover_entered.emit(self)

func _on_mouse_exited() -> void:
    Input.set_default_cursor_shape(Input.CURSOR_ARROW)
    EventBus.node_hover_exited.emit()
