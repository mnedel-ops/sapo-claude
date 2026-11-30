extends Screen
## Tela inicial: barra de progresso enche, depois "Toque para começar" leva ao Menu.

const LOAD_TIME := 2.4

@onready var _bar: ProgressBar = %LoadBar
@onready var _status: Label = %StatusLabel

var _can_start := false
var _tween: Tween


func on_enter(_data: Dictionary = {}) -> void:
	_can_start = false
	_bar.value = 0.0
	_status.text = "Carregando ..."
	_status.modulate.a = 1.0
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_bar, "value", 100.0, LOAD_TIME)
	_tween.tween_callback(_on_loaded)


func on_exit() -> void:
	if _tween:
		_tween.kill()


func _on_loaded() -> void:
	_can_start = true
	_status.text = "Toque para começar"
	_tween = create_tween().set_loops()
	_tween.tween_property(_status, "modulate:a", 0.35, 0.6)
	_tween.tween_property(_status, "modulate:a", 1.0, 0.6)


func on_back() -> void:
	pass


func _gui_input(event: InputEvent) -> void:
	if _can_start and event is InputEventMouseButton and event.pressed:
		_can_start = false
		go(UIState.Id.MENU, {}, UIState.Mode.REPLACE)
