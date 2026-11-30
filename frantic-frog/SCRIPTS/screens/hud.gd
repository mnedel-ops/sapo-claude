extends Screen
## HUD da partida: vidas, contador/barra de insetos, pausa, joystick e botões de ação.
## O gameplay deve chamar collect_insect() e lose_life(); o fim da partida leva a Vitória/Derrota.

signal move_changed(direction: Vector2)
signal jump_pressed
signal tongue_pressed

@onready var _lives: Array[Control] = [%Life1, %Life2, %Life3]
@onready var _insect_label: Label = %InsectLabel
@onready var _insect_bar: ProgressBar = %InsectBar
@onready var _btn_pause: UIButton = %BtnPause
@onready var _joystick: VirtualJoystick = %Joystick
@onready var _btn_jump: UIButton = %BtnJump
@onready var _btn_tongue: UIButton = %BtnTongue
@onready var _debug_bar: Control = %DebugBar
@onready var _btn_debug_insect: UIButton = %BtnDebugInsect
@onready var _btn_debug_life: UIButton = %BtnDebugLife


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE   # congela o jogo durante o Pause
	_btn_pause.pressed.connect(func(): go(UIState.Id.PAUSE))
	_joystick.direction_changed.connect(move_changed.emit)
	_btn_jump.pressed.connect(jump_pressed.emit)
	_btn_tongue.pressed.connect(tongue_pressed.emit)
	_btn_debug_insect.pressed.connect(collect_insect)
	_btn_debug_life.pressed.connect(lose_life)
	_debug_bar.visible = OS.is_debug_build()


func on_enter(data: Dictionary = {}) -> void:
	if not data.get("resume", false):
		GameData.start_run(GameData.current_slot)
	_refresh()


func on_exit() -> void:
	_joystick.reset()


func on_back() -> void:
	go(UIState.Id.PAUSE)


## Chamar quando o sapo pegar um inseto.
func collect_insect() -> void:
	if GameData.collect_insect():
		_end_run(true)
	else:
		_refresh()


## Chamar quando o sapo levar dano.
func lose_life() -> void:
	if GameData.lose_life():
		_end_run(false)
	else:
		_refresh()


func _end_run(won: bool) -> void:
	_refresh()
	GameData.finish_run(won)
	go(UIState.Id.VITORIA if won else UIState.Id.DERROTA, {}, UIState.Mode.REPLACE)


func _refresh() -> void:
	for i in _lives.size():
		_lives[i].modulate = Color.WHITE if i < GameData.run_lives else Color(0.15, 0.15, 0.15, 0.6)
	_insect_label.text = "%d/%d" % [GameData.run_insects, GameData.TARGET_INSECTS]
	_insect_bar.max_value = GameData.TARGET_INSECTS
	_insect_bar.value = GameData.run_insects
