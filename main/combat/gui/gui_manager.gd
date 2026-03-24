extends Control

const BUTTONS := [
    {
        "text": "end turn",
        "type": "end_turn"
    },
]

# PlayerSpawner
@onready var button_container: HBoxContainer = $Panel/PlayerSpawner/GridContainer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    _set_button_rack()

func _set_button_rack():
    for button in BUTTONS:
        var _btn = Button.new()
        _btn.button_up.connect(EventBus.unit_spawn_requested.emit)
        _btn.text = button["text"]
        button_container.add_child(_btn)
