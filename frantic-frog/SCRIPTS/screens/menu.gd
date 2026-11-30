extends Screen
## Menu principal: Jogar, Configurações, Sair, Álbum de Aliados e Álbum de Adversários.

@onready var _btn_jogar: UIButton = %BtnJogar
@onready var _btn_config: UIButton = %BtnConfig
@onready var _btn_sair: UIButton = %BtnSair
@onready var _btn_aliados: UIButton = %BtnAliados
@onready var _btn_adversarios: UIButton = %BtnAdversarios


func _ready() -> void:
	_btn_jogar.pressed.connect(func(): go(UIState.Id.SAVE))
	_btn_config.pressed.connect(func(): go(UIState.Id.SETTINGS))
	_btn_aliados.pressed.connect(func(): go(UIState.Id.ALBUM_ALIADOS))
	_btn_adversarios.pressed.connect(func(): go(UIState.Id.ALBUM_ADVERSARIOS))
	_btn_sair.pressed.connect(quit_game)


func on_back() -> void:
	pass   # no menu o botão voltar não faz nada
