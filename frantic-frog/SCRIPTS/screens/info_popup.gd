extends Screen
## Popup genérico (overlay). Recebe data = {"title": String, "body": String}.

@onready var _title: Label = %TitleLabel
@onready var _body: Label = %BodyLabel
@onready var _btn_fechar: UIButton = %BtnFechar


func _ready() -> void:
	_btn_fechar.pressed.connect(go_back)


func on_enter(data: Dictionary = {}) -> void:
	_title.text = data.get("title", "")
	_body.text = data.get("body", "")
