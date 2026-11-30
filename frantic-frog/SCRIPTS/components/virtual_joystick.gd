class_name VirtualJoystick
extends Control
## Joystick virtual simples (mouse ou toque). Desenhado por código; o front pode trocar por texturas.

signal direction_changed(direction: Vector2)

@export var base_color := Color(1, 1, 1, 0.25)
@export var knob_color := Color(1, 1, 1, 0.7)

var direction := Vector2.ZERO
var _dragging := false
var _knob_offset := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func _radius() -> float:
	return minf(size.x, size.y) * 0.5

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if _dragging:
			_update(event.position)
		else:
			reset()
	elif event is InputEventMouseMotion and _dragging:
		_update(event.position)

func _update(local_pos: Vector2) -> void:
	var offset := (local_pos - size * 0.5).limit_length(_radius())
	_knob_offset = offset
	direction = offset / _radius()
	direction_changed.emit(direction)
	queue_redraw()

func reset() -> void:
	_dragging = false
	_knob_offset = Vector2.ZERO
	direction = Vector2.ZERO
	direction_changed.emit(direction)
	queue_redraw()

func _draw() -> void:
	var c := size * 0.5
	draw_circle(c, _radius(), base_color)
	draw_arc(c, _radius(), 0.0, TAU, 48, Color(1, 1, 1, 0.5), 3.0)
	draw_circle(c + _knob_offset, _radius() * 0.38, knob_color)
