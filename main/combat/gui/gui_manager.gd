extends Control

const BUTTONS := [
    {
        "text": "end turn",
        "type": "end_turn"
    },
]

# PlayerSpawner
@onready var button_container: HBoxContainer = $Panel2/Panel/VBoxContainer/PlayerSpawner/GridContainer
@onready var units_container: HBoxContainer = $Panel2/Panel/VBoxContainer/ScrollContainer/HBoxContainer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    _set_button_rack()

func _set_button_rack():
    for button in BUTTONS:
        var _btn = Button.new()
        _btn.button_up.connect(EventBus.end_turn.emit)
        _btn.text = button["text"]
        button_container.add_child(_btn)
