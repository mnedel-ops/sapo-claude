@tool
class_name UIToggle
extends UIButton
## Botão liga/desliga (toggle_mode). Mesmo layout do UIButton + Track/Knob (Panels) desenhando o interruptor.
## Emite `toggled(on)` do Button. Use `set_on(v)` para mudar sem disparar o signal.

const TRACK_SIZE := Vector2(96, 40)

var _track: Panel
var _knob: Panel
var _knob_tween: Tween


func _ready() -> void:
	toggle_mode = true
	_track = get_node_or_null("Track")
	_knob = get_node_or_null("Track/Knob")
	super()
	toggled.connect(_on_toggled)
	_apply_visual(false)


func set_on(value: bool) -> void:
	set_pressed_no_signal(value)
	_apply_visual(false)


func _text_area_ratio() -> float:
	return 0.58


func _relayout() -> void:
	super()
	if _track == null:
		return
	_track.size = TRACK_SIZE
	_track.position = Vector2((size.x - TRACK_SIZE.x) * 0.5, size.y - TRACK_SIZE.y - padding * 0.5)
	_knob.size = Vector2(TRACK_SIZE.y - 8, TRACK_SIZE.y - 8)
	_apply_visual(false)


func _on_toggled(_on: bool) -> void:
	_apply_visual(true)


func _apply_visual(animate: bool) -> void:
	if _track == null or _knob == null:
		return
	_track.theme_type_variation = &"SwitchTrackOn" if button_pressed else &"SwitchTrackOff"
	var x := TRACK_SIZE.x - _knob.size.x - 4.0 if button_pressed else 4.0
	if _knob_tween:
		_knob_tween.kill()
	if animate and not Engine.is_editor_hint():
		_knob_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_knob_tween.tween_property(_knob, "position", Vector2(x, 4), 0.15)
	else:
		_knob.position = Vector2(x, 4)
