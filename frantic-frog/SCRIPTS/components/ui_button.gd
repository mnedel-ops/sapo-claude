@tool
class_name UIButton
extends Button
## Botão da UI. O próprio Button é a "caixa" e guarda três nós filhos (sem Containers):
##   Icon (TextureRect) · Label · SubLabel (Label opcional, linha de baixo)
## O layout dos filhos é calculado aqui; o visual (cor/forma) vem do Theme via `theme_type_variation`
## (ButtonGreen, ButtonBlue, ButtonOrange, ButtonPurple, ButtonRed, ButtonWood).

@export var label_text := "":
	set(v):
		label_text = v
		_refresh()
@export var sub_text := "":
	set(v):
		sub_text = v
		_refresh()
@export var icon_texture: Texture2D:
	set(v):
		icon_texture = v
		_refresh()
@export_enum("Esquerda", "Direita") var icon_side := 0:
	set(v):
		icon_side = v
		_refresh()
@export var icon_flip := false:
	set(v):
		icon_flip = v
		_refresh()
## 0 = automático (altura do botão menos o padding).
@export var icon_size := 0.0:
	set(v):
		icon_size = v
		_refresh()
@export var padding := 12.0:
	set(v):
		padding = v
		_refresh()
## Reduz a fonte até o texto caber na largura disponível.
@export var fit_text := true:
	set(v):
		fit_text = v
		_refresh()
## Animação de escala ao tocar / passar o mouse.
@export var press_feedback := true

var _icon: TextureRect
var _label: Label
var _sub: Label
var _tween: Tween


func _ready() -> void:
	_icon = get_node_or_null("Icon")
	_label = get_node_or_null("Label")
	_sub = get_node_or_null("SubLabel")
	for c in get_children():
		if c is Control:
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text = ""
	resized.connect(_on_resized)
	if not Engine.is_editor_hint():
		button_down.connect(_animate.bind(0.93))
		button_up.connect(_animate.bind(1.0))
		mouse_entered.connect(_on_hover.bind(true))
		mouse_exited.connect(_on_hover.bind(false))
	_on_resized()


func _on_resized() -> void:
	pivot_offset = size * 0.5
	_refresh()


## Recalcula textos e posições dos filhos.
func _refresh() -> void:
	if not is_node_ready() or _label == null:
		return
	text = ""
	_label.text = label_text
	if _sub:
		_sub.text = sub_text
		_sub.visible = not sub_text.is_empty()
	if _icon:
		_icon.texture = icon_texture
		_icon.visible = icon_texture != null
		_icon.flip_h = icon_flip
		_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_relayout()


## Calcula a área do texto e posiciona o ícone. Subclasses sobrescrevem `_text_area_ratio`.
func _relayout() -> void:
	var h := size.y
	var left := padding
	var right := size.x - padding
	if _icon and icon_texture:
		var isz := icon_size if icon_size > 0.0 else maxf(h - padding * 2.0, 0.0)
		isz = minf(isz, size.x * 0.5)
		_icon.size = Vector2(isz, isz)
		if icon_side == 0:
			_icon.position = Vector2(padding, (h - isz) * 0.5)
			left = padding + isz + padding * 0.5
		else:
			_icon.position = Vector2(size.x - padding - isz, (h - isz) * 0.5)
			right = size.x - padding - isz - padding * 0.5
	var width := maxf(right - left, 0.0)
	var area_h := h * _text_area_ratio()
	_label.clip_text = true   # sem isso o Label cresce além do botão antes do fit
	_fit(_label, width)
	if sub_text.is_empty() or _sub == null:
		_label.position = Vector2(left, 0)
		_label.size = Vector2(width, area_h)
	else:
		_sub.clip_text = true
		_fit(_sub, width)
		_label.position = Vector2(left, 0)
		_label.size = Vector2(width, area_h * 0.58)
		_sub.position = Vector2(left, area_h * 0.58)
		_sub.size = Vector2(width, area_h * 0.38)


func _text_area_ratio() -> float:
	return 1.0


## Diminui a fonte até caber. Parte do tamanho definido pelo Theme.
func _fit(label: Label, width: float) -> void:
	label.remove_theme_font_size_override("font_size")
	if not fit_text or label.text.is_empty():
		return
	var font := label.get_theme_font("font")
	var base_size := label.get_theme_font_size("font_size")
	var outline := label.get_theme_constant("outline_size") * 2
	var fs := base_size
	while fs > 8 and font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + outline > width:
		fs -= 1
	if fs != base_size:
		label.add_theme_font_size_override("font_size", fs)


func _animate(target_scale: float) -> void:
	if not press_feedback or not is_inside_tree():
		return
	if _tween:
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "scale", Vector2.ONE * target_scale, 0.12)


func _on_hover(inside: bool) -> void:
	if not button_pressed or not toggle_mode:
		_animate(1.04 if inside else 1.0)
