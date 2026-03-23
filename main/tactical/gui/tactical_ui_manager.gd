class_name TacticalUIManager extends CanvasLayer

signal on_engage_requested(node: GameNode)

# Resource Panel
@onready var gold_label: Label = $ResourcePanel/MarginContainer/GoldLabel
# Tooltip Panel
@onready var tooltip_panel: PanelContainer = $TooltipPanel
@onready var node_info_label: Label = $TooltipPanel/MarginContainer/NodeInfoLabel
# Selection Panel
@onready var selection_panel: PanelContainer = $SelectionPanel
@onready var selection_info: Label = $SelectionPanel/MarginContainer/VBoxContainer/SelectionInfo
@onready var engage_button: Button = $SelectionPanel/MarginContainer/VBoxContainer/EngageButton
# Squad Panel
@onready var squad_panel: PanelContainer = $SquadPanel

var _selected_node: GameNode = null

func _ready() -> void:
    # Connect to EventBus signals
    EventBus.node_hover_entered.connect(_on_node_hover_entered)
    EventBus.node_hover_exited.connect(tooltip_panel.hide)
    EventBus.node_selected.connect(_on_node_selected)
    # Hide UI elements initially
    tooltip_panel.hide()
    selection_panel.hide()
    # Connect button
    engage_button.pressed.connect(_on_engage_pressed)
    
func update_gold_display(gold:int=0) -> void:
    gold_label.text = "Gold: %d" % gold

func _on_node_hover_entered(node: GameNode) -> void:
    _update_tooltip(node)
    tooltip_panel.show()

func _update_tooltip(node: GameNode) -> void:
    # Update tooltip position
    var _screen_pos = node.get_global_transform_with_canvas().origin
    tooltip_panel.position = _screen_pos + Vector2(-74, -86)
    # Update tooltip content
    node_info_label.text = "%s\nDifficulty: %s" % [
        node.Factions.find_key(node.faction),
        _get_difficulty_text(node.difficulty)
    ]

func _get_difficulty_text(difficulty: float) -> String:
    if difficulty < 30: return "Easy"
    elif difficulty < 60: return "Medium"
    return "Hard"

func _on_node_selected(node: GameNode) -> void:
    _selected_node = node
    selection_panel.show()
    _update_selection_panel(node)

func _update_selection_panel(node: GameNode) -> void:
    selection_info.text = "Faction: %s\nSelected: %s\nDifficulty: %s" % [
        node.Factions.find_key(node.faction),
        node.node_name.to_pascal_case() + " node",
        str(int(node.difficulty + 1)) + "%"
    ]

func _on_engage_pressed() -> void:
    selection_panel.hide()
    if _selected_node:
        on_engage_requested.emit(_selected_node)
