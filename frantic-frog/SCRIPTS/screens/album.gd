extends Screen
## Álbum em carrossel (usado para Aliados e Adversários). Troca de página por setas ou arrastando.

enum Kind { ALIADOS, ADVERSARIOS }

const CARD_SCENE := preload("res://SCENES/components/album_card.tscn")
const ICON_ALIADOS := preload("res://ENTITIES/ICON/AmigoAlbum.png")
const ICON_ADVERSARIOS := preload("res://ENTITIES/ICON/InimigoAlbum.png")
const CARDS_PER_PAGE := 4
const CARD_SIZE := Vector2(215, 300)
const CARD_GAP := 18.0
const SWIPE_MIN := 70.0

@export var kind: Kind = Kind.ALIADOS

@onready var _title: Label = %TitleLabel
@onready var _btn_voltar: UIButton = %BtnVoltar
@onready var _btn_menu: UIButton = %BtnMenu
@onready var _btn_prev: UIButton = %BtnPrev
@onready var _btn_next: UIButton = %BtnNext
@onready var _viewport: Control = %CardsViewport
@onready var _pages: Control = %Pages
@onready var _dots: Control = %Dots

var _page := 0
var _page_count := 1
var _drag_start := Vector2.ZERO
var _dragging := false
var _tween: Tween


func _ready() -> void:
	_btn_voltar.pressed.connect(go_back)
	_btn_menu.pressed.connect(go_home)
	_btn_prev.pressed.connect(change_page.bind(-1))
	_btn_next.pressed.connect(change_page.bind(1))
	_viewport.gui_input.connect(_on_viewport_input)
	_title.text = "Coleção de Aliados" if kind == Kind.ALIADOS else "Coleção de Adversários"


func on_enter(_data: Dictionary = {}) -> void:
	_build_cards()
	_set_page(0, false)


func _build_cards() -> void:
	for c in _pages.get_children():
		c.queue_free()
	var entries: Array[Dictionary] = AlbumData.ALIADOS if kind == Kind.ALIADOS else AlbumData.ADVERSARIOS
	var unlocked: Array[int] = GameData.allies_unlocked if kind == Kind.ALIADOS else GameData.enemies_unlocked
	var icon := ICON_ALIADOS if kind == Kind.ALIADOS else ICON_ADVERSARIOS
	_page_count = maxi(ceili(entries.size() / float(CARDS_PER_PAGE)), 1)
	var page_w := _viewport.size.x
	var row_w := CARDS_PER_PAGE * CARD_SIZE.x + (CARDS_PER_PAGE - 1) * CARD_GAP
	for i in entries.size():
		var card: AlbumCard = CARD_SCENE.instantiate()
		_pages.add_child(card)
		var page := i / CARDS_PER_PAGE
		var col := i % CARDS_PER_PAGE
		card.position = Vector2(page * page_w + (page_w - row_w) * 0.5 + col * (CARD_SIZE.x + CARD_GAP), 0)
		card.size = CARD_SIZE
		card.setup(entries[i], icon, i, unlocked.has(i))
	_build_dots()


func _build_dots() -> void:
	for d in _dots.get_children():
		d.queue_free()
	var dot := 16.0
	var gap := 14.0
	var total := _page_count * dot + (_page_count - 1) * gap
	for i in _page_count:
		var p := Panel.new()
		p.name = "Dot%d" % i
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.size = Vector2(dot, dot)
		p.position = Vector2((_dots.size.x - total) * 0.5 + i * (dot + gap), 0)
		_dots.add_child(p)


func change_page(delta: int) -> void:
	_set_page(_page + delta, true)


func _set_page(index: int, animate: bool) -> void:
	_page = clampi(index, 0, _page_count - 1)
	var target_x := -_page * _viewport.size.x
	if _tween:
		_tween.kill()
	if animate:
		_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_property(_pages, "position:x", target_x, 0.3)
	else:
		_pages.position.x = target_x
	_btn_prev.disabled = _page == 0
	_btn_next.disabled = _page >= _page_count - 1
	_btn_prev.modulate.a = 0.4 if _btn_prev.disabled else 1.0
	_btn_next.modulate.a = 0.4 if _btn_next.disabled else 1.0
	for i in _dots.get_child_count():
		_dots.get_child(i).theme_type_variation = &"PanelDotActive" if i == _page else &"PanelDot"


func _on_viewport_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging = true
			_drag_start = event.position
		elif _dragging:
			_dragging = false
			var dx: float = event.position.x - _drag_start.x
			if absf(dx) >= SWIPE_MIN:
				change_page(-1 if dx > 0.0 else 1)
