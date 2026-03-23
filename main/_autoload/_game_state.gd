extends Node

# Persistent game data
var current_gold: int = 0
var unlocked_nodes: Array[GameNode] = []
var settings: GameSettings = GameSettings.new()

func _ready() -> void:
    settings.load_saved()

func save_game() -> void:
    # TODO: Implement save system
    pass

func load_game() -> void:
    # TODO: Implement load system
    pass

func save_game_settings():
    settings.apply_changes()
    settings.save_current()
