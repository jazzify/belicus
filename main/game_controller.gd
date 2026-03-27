class_name MainGame extends Node2D

var level_manager_scene: PackedScene = preload("res://main/combat/level_manager.tscn")

@onready var tactic_camera: TacticCamera = $TacticCamera
@onready var tactic_manager: TacticManager = $TacticManager
@onready var tactic_ui_manager: TacticalUIManager = $TacticManager/TacticalUIManager

var last_camera_position: Vector2

func _ready() -> void:
    EventBus.node_selected.connect(_on_node_selected)
    EventBus.combat_ended.connect(_on_combat_ended)
    tactic_ui_manager.on_engage_requested.connect(_on_combat_requested)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey:
        if event.keycode == KEY_ESCAPE:
            EventBus.combat_ended.emit(true)
            return_to_tactical_map()

func return_to_tactical_map() -> void:
    tactic_camera.enabled = true
    tactic_manager.set_process_input(true)
    tactic_manager.show()
    tactic_ui_manager.show()
    tactic_camera.set_active(false)
    tactic_camera.focus_on(last_camera_position)

func _on_node_selected(node: GameNode) -> void:
    last_camera_position = node.position
    tactic_camera.focus_on(last_camera_position)

func _on_combat_requested(game_node: GameNode) -> void:
    tactic_ui_manager.hide()
    var level_manager: LevelManager = level_manager_scene.instantiate()
    level_manager.game_node = game_node
    add_child(level_manager)
    tactic_camera.enabled = false
    tactic_manager.hide()
    tactic_manager.set_process_input(false)

func _on_combat_ended(_victory: bool) -> void:
    return_to_tactical_map()
