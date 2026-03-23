class_name MapController
extends Node2D

var level_manager_scene: PackedScene = preload("res://main/combat/level_manager.tscn")

@onready var game_camera: GameCamera = $GameCamera
@onready var tactic_manager: TacticManager = $TacticManager
@onready var tactical_ui_manager: TacticalUIManager = $TacticManager/TacticalUIManager

var last_camera_position: Vector2

func _ready() -> void:
    # UI selects nodes (shows info panel)
    EventBus.node_selected.connect(_on_node_selected)
    # Combat ends, return to tactical
    EventBus.combat_ended.connect(_on_combat_ended)
    tactical_ui_manager.on_engage_requested.connect(_on_combat_requested)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey:
        if event.keycode == KEY_ESCAPE:
            EventBus.combat_ended.emit(true)
            return_to_tactical_map()

func return_to_tactical_map() -> void:
    tactic_manager.show()
    tactical_ui_manager.show()
    game_camera.focus_on(last_camera_position)

func _on_node_selected(node: GameNode) -> void:
    last_camera_position = node.position
    game_camera.focus_on(last_camera_position)

func _on_combat_requested(game_node: GameNode) -> void:
    tactical_ui_manager.hide()
    game_camera.focus_on(Vector2.ZERO + Vector2(2, 2))
    var level_manager: LevelManager = level_manager_scene.instantiate()
    level_manager.game_node = game_node
    add_child(level_manager)
    tactic_manager.hide()

func _on_combat_ended(_victory: bool) -> void:
    return_to_tactical_map()
