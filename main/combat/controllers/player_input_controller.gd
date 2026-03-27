class_name PlayerInputController extends Node

signal intent_ready(intent: ActionIntent)

@onready var combat_camera: CombatCamera = $"../CombatCamera"
@onready var battle_manager: BattleManager = $"../BattleManager"
@onready var base_layer: TileMapLayer = $"../Maps/Base"
@onready var highlighter: Highlighter = $"../Highlighter"

enum State { IDLE, UNIT_SELECTED, AWAITING_MOVE_TARGET, AWAITING_ATTACK_TARGET }

var state: State = State.IDLE
var selected_unit: Unit = null

func _unhandled_input(event: InputEvent) -> void:
    if not event is InputEventMouseButton:
        return
    combat_camera.handle_mouse_wheel(event)
    if not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
        return
    _handle_mouse_button(event)

func _handle_mouse_button(event: InputEventMouseButton):
    var world_pos = get_viewport().get_canvas_transform().affine_inverse() * event.position
    var cell = base_layer.local_to_map(base_layer.to_local(world_pos))
    match state:
        State.IDLE, State.UNIT_SELECTED:
            _handle_selection_click(cell)
        #State.AWAITING_MOVE_TARGET:
            #_handle_move_target_click(cell)
        #State.AWAITING_ATTACK_TARGET:
            #_handle_attack_target_click(cell)

func _handle_selection_click(cell: Vector2i) -> void:
    var unit: Unit = battle_manager.get_unit_at(cell)
    if unit and unit.unit_owner == Unit.Owner.PLAYER:
        selected_unit = unit
        state = State.UNIT_SELECTED
        unit.selected.emit(unit)
        #highlighter.persist_highlight(cell)
    else:
        _cancel()

#func _handle_move_target_click(cell: Vector2i) -> void:
    #if not PathfindingSystem.get_reachable_cells(selected_unit.grid_position, selected_unit.stats.mobility).has(cell):
        #_cancel()
        #return
#
    #var intent = ActionIntent.new()
    #intent.type = ActionIntent.Type.MOVE
    #intent.acting_unit = selected_unit
    #intent.target_cell = cell
#
    #_cancel()  # reset state before emitting
    #intent_ready.emit(intent)
#
#func _handle_attack_target_click(cell: Vector2i) -> void:
    #var target = GridSystem.get_unit_at(cell)
    #if not target or target.team == selected_unit.team:
        #_cancel()
        #return
#
    #var intent = ActionIntent.new()
    #intent.type = ActionIntent.Type.ATTACK
    #intent.acting_unit = selected_unit
    #intent.target_unit = target
#
    #_cancel()
    #intent_ready.emit(intent)

# Called by UI action buttons (Move, Attack, etc.)
func request_move_target() -> void:
    if selected_unit:
        state = State.AWAITING_MOVE_TARGET

func request_attack_target() -> void:
    if selected_unit:
        state = State.AWAITING_ATTACK_TARGET

func _cancel() -> void:
    state = State.IDLE
    selected_unit = null
