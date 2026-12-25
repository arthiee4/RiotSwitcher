class_name UpperSide
extends Control

# Drag handle for the borderless window.

var _dragging := false
var _drag_offset := Vector2i.ZERO


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if _dragging:
			# Screen pixels, not event.position: that one is scaled by the window resolution.
			_drag_offset = DisplayServer.mouse_get_position() - DisplayServer.window_get_position()

	if event is InputEventMouseMotion and _dragging:
		DisplayServer.window_set_position(DisplayServer.mouse_get_position() - _drag_offset)
