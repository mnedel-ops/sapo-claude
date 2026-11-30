extends Screen
## Pause (overlay sobre o HUD): continuar, configurações, reiniciar e sair + progresso da fase.

@onready var _btn_continuar: UIButton = %BtnContinuar
@onready var _btn_config: UIButton = %BtnConfig
@onready var _btn_reiniciar: UIButton = %BtnReiniciar
@onready var _btn_sair: UIButton = %BtnSair
@onready var _bar: ProgressBar = %ProgressBar
@onready var _progress_label: Label = %ProgressLabel


func _ready() -> void:
	_btn_continuar.pressed.connect(go_back)
	_btn_config.pressed.connect(func(): go(UIState.Id.SETTINGS))
	_btn_reiniciar.pressed.connect(func(): go(UIState.Id.LOADING, {"next": UIState.Id.HUD}, UIState.Mode.RESET))
	_btn_sair.pressed.connect(_on_sair)


func on_enter(_data: Dictionary = {}) -> void:
	_bar.max_value = GameData.TARGET_INSECTS
	_bar.value = GameData.run_insects
	_progress_label.text = "%d/%d insetos" % [GameData.run_insects, GameData.TARGET_INSECTS]


func _on_sair() -> void:
	GameData.save_all()
	go_home()
