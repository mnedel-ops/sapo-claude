extends Screen
## Configurações: toggles de áudio (persistem) e botões que abrem o popup de informações.

const INFO := {
	"controles": {
		"title": "Controles",
		"body": "Use o joystick para mover o sapo.\nToque no botão de pulo para saltar.\nToque no botão da língua para pegar insetos.",
	},
	"documentos": {
		"title": "Documentos",
		"body": "Aqui ficarão os documentos do jogo, como a política de privacidade.",
	},
	"termos": {
		"title": "Termos de Uso",
		"body": "Este jogo não tem chat, anúncios nem compras dentro do aplicativo.",
	},
	"redes": {
		"title": "Redes Sociais",
		"body": "Em breve você poderá nos encontrar nas redes sociais!",
	},
}

@onready var _btn_voltar: UIButton = %BtnVoltar
@onready var _btn_menu: UIButton = %BtnMenu
@onready var _toggle_sfx: UIToggle = %ToggleSfx
@onready var _toggle_music: UIToggle = %ToggleMusic


func _ready() -> void:
	_btn_voltar.pressed.connect(go_back)
	_btn_menu.pressed.connect(go_home)
	_toggle_sfx.toggled.connect(_on_sfx_toggled)
	_toggle_music.toggled.connect(_on_music_toggled)
	%BtnControles.pressed.connect(_open_info.bind("controles"))
	%BtnDocumentos.pressed.connect(_open_info.bind("documentos"))
	%BtnTermos.pressed.connect(_open_info.bind("termos"))
	%BtnRedes.pressed.connect(_open_info.bind("redes"))


func on_enter(_data: Dictionary = {}) -> void:
	_toggle_sfx.set_on(GameData.sfx_on)
	_toggle_music.set_on(GameData.music_on)


func _on_sfx_toggled(on: bool) -> void:
	GameData.sfx_on = on
	GameData.apply_audio()
	GameData.save_all()


func _on_music_toggled(on: bool) -> void:
	GameData.music_on = on
	GameData.apply_audio()
	GameData.save_all()


func _open_info(key: String) -> void:
	go(UIState.Id.INFO, INFO[key])
