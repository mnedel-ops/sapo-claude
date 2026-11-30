extends Screen
## Escolha de arquivo (3 slots). Tocar no slot cria/continua o jogo e vai para o Loading -> HUD.

const ICON_USED := preload("res://ENTITIES/ICON/AmigoAlbum.png")
const CONFIRM_TIME := 2.0

@onready var _slots: Array[UIButton] = [%Slot0, %Slot1, %Slot2]
@onready var _deletes: Array[UIButton] = [%Delete0, %Delete1, %Delete2]
@onready var _btn_voltar: UIButton = %BtnVoltar
@onready var _btn_home: UIButton = %BtnHome

var _confirming := -1
var _confirm_timer: SceneTreeTimer


func _ready() -> void:
	_btn_voltar.pressed.connect(go_back)
	_btn_home.pressed.connect(go_home)
	for i in GameData.SLOT_COUNT:
		_slots[i].pressed.connect(_on_slot_pressed.bind(i))
		_deletes[i].pressed.connect(_on_delete_pressed.bind(i))


func on_enter(_data: Dictionary = {}) -> void:
	_confirming = -1
	_refresh()


func _refresh() -> void:
	for i in GameData.SLOT_COUNT:
		_slots[i].label_text = GameData.slot_title(i)
		_slots[i].sub_text = GameData.slot_summary(i)
		_slots[i].icon_texture = ICON_USED if GameData.slot_used(i) else null
		_deletes[i].visible = GameData.slot_used(i)
		_deletes[i].label_text = "Certeza?" if _confirming == i else "Apagar"


func _on_slot_pressed(i: int) -> void:
	GameData.start_run(i)
	go(UIState.Id.LOADING, {"next": UIState.Id.HUD}, UIState.Mode.REPLACE)


func _on_delete_pressed(i: int) -> void:
	if _confirming == i:
		GameData.delete_slot(i)
		_confirming = -1
	else:
		_confirming = i
		_confirm_timer = get_tree().create_timer(CONFIRM_TIME)
		_confirm_timer.timeout.connect(_cancel_confirm.bind(i))
	_refresh()


func _cancel_confirm(i: int) -> void:
	if _confirming == i:
		_confirming = -1
		_refresh()
