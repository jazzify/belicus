class_name PlayerInputController extends Node

signal mouse_click_at(pos: Vector2)
signal mouse_wheel_move(button: MouseButton)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton:
        if event.button_index in [
            MOUSE_BUTTON_WHEEL_UP,
            MOUSE_BUTTON_WHEEL_DOWN
        ]:
            mouse_wheel_move.emit(event.button_index)
        if not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
            return
        _handle_mouse_button(event)

func _handle_mouse_button(event: InputEventMouseButton):
    var world_pos = get_viewport().get_canvas_transform().affine_inverse() * event.position
    mouse_click_at.emit(world_pos)
