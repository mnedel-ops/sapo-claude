extends Screen
## Vitória / Derrota (mesma cena e script; `won` escolhe os textos).

@export var won := true

@onready var _title: Label = %TitleLabel
@onready var _insects: Label = %InsectsLabel
@onready var _btn_repetir: UIButton = %BtnRepetir
@onready var _btn_menu: UIButton = %BtnMenu


func _ready() -> void:
	_title.text = "Vitória!" if won else "Derrota!"
	if not won:
		%Background.modulate = Color(0.45, 0.45, 0.6)
	_btn_repetir.label_text = "Jogar de novo" if won else "Tentar de novo"
	_btn_repetir.pressed.connect(func(): go(UIState.Id.LOADING, {"next": UIState.Id.HUD}, UIState.Mode.RESET))
	_btn_menu.pressed.connect(go_home)


func on_enter(_data: Dictionary = {}) -> void:
	_insects.text = "%d/%d insetos" % [GameData.run_insects, GameData.TARGET_INSECTS]
	_title.pivot_offset = _title.size * 0.5
	_title.scale = Vector2.ZERO
	create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(_title, "scale", Vector2.ONE, 0.5)


func on_back() -> void:
	go_home()
