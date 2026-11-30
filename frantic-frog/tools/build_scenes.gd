extends SceneTree
## Gera as cenas (componentes, telas e main.tscn). ATENÇÃO: sobrescreve as cenas.
## Use só para recriar do zero (depois de editar as cenas no editor, NÃO rode de novo):
##   godot --headless --path . --import
##   godot --headless --path . --script tools/build_scenes.gd -- components
##   godot --headless --path . --script tools/build_scenes.gd -- screens
## (duas etapas porque album.gd faz preload de album_card.tscn)

const BTN := "res://SCENES/components/ui_button.tscn"
const TOGGLE := "res://SCENES/components/ui_toggle.tscn"
const CARD := "res://SCENES/components/album_card.tscn"
const E := "res://ENTITIES/"
const I := "res://ENTITIES/ICON/"

var S := load("res://SCRIPTS/core/ui_state.gd")

func _init() -> void:
	DirAccess.make_dir_recursive_absolute("res://SCENES/components")
	DirAccess.make_dir_recursive_absolute("res://SCENES/screens")
	var stage := "screens"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		stage = args[0]
	if stage == "components":
		_ui_button()
		_ui_toggle()
		_album_card()
	else:
		_start_loading()
		_menu()
		_settings()
		_info()
		_album()
		_save_screen()
		_loading()
		_hud()
		_pause()
		_result()
		_main()
	print("scenes ok: ", stage)
	quit()

# ----------------------------------------------------------------------------
# helpers
# ----------------------------------------------------------------------------
func _pack(root: Node, path: String) -> void:
	var ps := PackedScene.new()
	assert(ps.pack(root) == OK, "pack falhou: " + path)
	assert(ResourceSaver.save(ps, path) == OK, "save falhou: " + path)
	root.free()

func _add(parent: Node, node: Node, node_name: String, root: Node, unique := false) -> Node:
	node.name = node_name
	parent.add_child(node)
	node.owner = root
	node.unique_name_in_owner = unique
	return node

## Posiciona por âncora. tl/tr/bl/br: x,y = distância da borda; tc/bc/c: x = deslocamento do centro (X), y = distância de cima/baixo/centro.
func _place(n: Control, x: float, y: float, w: float, h: float, a := "tl") -> void:
	match a:
		"tl": _anc(n, 0, 0, x, y, x + w, y + h)
		"tr": _anc(n, 1, 0, -x - w, y, -x, y + h, 1, 0)
		"bl": _anc(n, 0, 1, x, -y - h, x + w, -y, 0, 1)
		"br": _anc(n, 1, 1, -x - w, -y - h, -x, -y, 1, 1)
		"tc": _anc(n, .5, 0, x - w / 2, y, x + w / 2, y + h, .5, 0)
		"bc": _anc(n, .5, 1, x - w / 2, -y - h, x + w / 2, -y, .5, 1)
		"c": _anc(n, .5, .5, x - w / 2, y - h / 2, x + w / 2, y + h / 2, .5, .5)
		"tw": _anc(n, 0, 0, x, y, -x, y + h, 1, 0)
		"full": n.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _anc(n: Control, al: float, at: float, ol: float, ot: float, o_r: float, ob: float, ar := -1.0, ab := -1.0) -> void:
	n.anchor_left = al
	n.anchor_top = at
	n.anchor_right = al if ar < 0 else ar
	n.anchor_bottom = at if ab < 0 else ab
	n.offset_left = ol
	n.offset_top = ot
	n.offset_right = o_r
	n.offset_bottom = ob
	n.grow_horizontal = Control.GROW_DIRECTION_BOTH
	n.grow_vertical = Control.GROW_DIRECTION_BOTH

func _screen(node_name: String, script: String, theme: String, id: int, overlay := false) -> Control:
	var r := Control.new()
	r.name = node_name
	r.set_script(load("res://SCRIPTS/screens/%s.gd" % script))
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.theme = load("res://THEMES/section_%s.tres" % theme)
	r.set("state_id", id)
	r.set("overlay", overlay)
	return r

func _img(parent: Node, root: Node, node_name: String, path: String, mode := TextureRect.STRETCH_KEEP_ASPECT_COVERED, unique := false) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = mode
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(parent, t, node_name, root, unique)
	_place(t, 0, 0, 0, 0, "full")
	return t

func _lbl(parent: Node, root: Node, node_name: String, text: String, x: float, y: float, w: float, h: float, a := "tl", variation := "", unique := false, size := 0) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if variation != "":
		l.theme_type_variation = variation
	if size > 0:
		l.add_theme_font_size_override("font_size", size)
	_add(parent, l, node_name, root, unique)
	_place(l, x, y, w, h, a)
	return l

func _panel(parent: Node, root: Node, node_name: String, variation: String, x: float, y: float, w: float, h: float, a := "tl", block_mouse := false, unique := false) -> Panel:
	var p := Panel.new()
	p.theme_type_variation = variation
	p.mouse_filter = Control.MOUSE_FILTER_STOP if block_mouse else Control.MOUSE_FILTER_IGNORE
	_add(parent, p, node_name, root, unique)
	_place(p, x, y, w, h, a)
	return p

func _btn(parent: Node, root: Node, node_name: String, text: String, x: float, y: float, w: float, h: float, a := "tl", variation := "", icon := "", sub := "", scene := BTN) -> Button:
	var b: Button = load(scene).instantiate()
	_add(parent, b, node_name, root, true)
	_place(b, x, y, w, h, a)
	if variation != "":
		b.theme_type_variation = variation
	b.set("label_text", text)
	if sub != "":
		b.set("sub_text", sub)
	if icon != "":
		b.set("icon_texture", load(icon))
	return b

func _topbar(root: Node, title: String, title_unique := true) -> void:
	_panel(root, root, "TopBar", "PanelBar", 0, 0, 0, 100, "tw")
	_lbl(root, root, "TitleLabel", title, 0, 22, 520, 60, "tc", "LabelTitle", title_unique)
	var v := _btn(root, root, "BtnVoltar", "Voltar", 14, 14, 200, 72, "tl", "ButtonBlue", I + "Voltar.png")
	var m := _btn(root, root, "BtnMenu", "Menu", 14, 14, 200, 72, "tr", "ButtonPurple", I + "House.png")

# ----------------------------------------------------------------------------
# COMPONENTES
# ----------------------------------------------------------------------------
func _button_children(root: Button) -> void:
	var icon := TextureRect.new()
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(root, icon, "Icon", root)
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(root, l, "Label", root)
	var sub := Label.new()
	sub.theme_type_variation = "LabelSmall"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub.visible = false
	_add(root, sub, "SubLabel", root)

func _ui_button() -> void:
	var b := Button.new()
	b.name = "UIButton"
	b.set_script(load("res://SCRIPTS/components/ui_button.gd"))
	b.custom_minimum_size = Vector2(80, 50)
	b.size = Vector2(260, 80)
	b.focus_mode = Control.FOCUS_NONE
	_button_children(b)
	_pack(b, BTN)

func _ui_toggle() -> void:
	var b := Button.new()
	b.name = "UIToggle"
	b.set_script(load("res://SCRIPTS/components/ui_toggle.gd"))
	b.custom_minimum_size = Vector2(120, 100)
	b.size = Vector2(300, 130)
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	_button_children(b)
	var track := Panel.new()
	track.theme_type_variation = "SwitchTrackOff"
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(b, track, "Track", b)
	var knob := Panel.new()
	knob.theme_type_variation = "SwitchKnob"
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(track, knob, "Knob", b)
	_pack(b, TOGGLE)

func _album_card() -> void:
	var r := Control.new()
	r.name = "AlbumCard"
	r.set_script(load("res://SCRIPTS/components/album_card.gd"))
	r.custom_minimum_size = Vector2(215, 300)
	r.size = Vector2(215, 300)
	r.mouse_filter = Control.MOUSE_FILTER_PASS
	var frame := _panel(r, r, "Frame", "PanelCardOrange", 0, 0, 0, 0, "full", false, true)
	var art := _img(r, r, "Art", I + "AmigoAlbum.png", TextureRect.STRETCH_KEEP_ASPECT_CENTERED, true)
	_place(art, 22, 26, 171, 150, "tl")
	_lbl(r, r, "NameLabel", "Nome", 8, 184, 199, 44, "tl", "LabelDark", true, 17).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl(r, r, "DescLabel", "Descrição", 12, 222, 191, 76, "tl", "LabelDark", true, 12).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var lock := _lbl(r, r, "Lock", "?", 22, 26, 171, 150, "tl", "", true, 72)
	_pack(r, CARD)

# ----------------------------------------------------------------------------
# TELAS
# ----------------------------------------------------------------------------
func _start_loading() -> void:
	var r := _screen("StartLoading", "start_loading", "start_loading", S.Id.START_LOADING)
	_img(r, r, "Background", E + "firstLoadBackground.png")
	_img(r, r, "Logo", E + "Marca.png")
	_lbl(r, r, "StatusLabel", "Carregando ...", 0, 62, 500, 34, "bc", "", true)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(r, bar, "LoadBar", r, true)
	_place(bar, 0, 35, 331, 27, "bc")
	_pack(r, "res://SCENES/screens/start_loading.tscn")

func _menu() -> void:
	var r := _screen("Menu", "menu", "menu", S.Id.MENU)
	_img(r, r, "Background", E + "main.png")
	_img(r, r, "Logo", E + "Marca.png")
	_btn(r, r, "BtnJogar", "Jogar", 51, 202, 279, 92, "tr", "", I + "Play.png")
	_btn(r, r, "BtnConfig", "Configurações", 51, 306, 279, 78, "tr", "ButtonBlue", I + "Gear.png")
	_btn(r, r, "BtnSair", "Sair", 51, 392, 279, 78, "tr", "ButtonRed")
	_btn(r, r, "BtnAliados", "Álbum 1", 37, 209, 275, 110, "tl", "ButtonOrange", I + "AmigoAlbum.png", "Insetos Amigos")
	_btn(r, r, "BtnAdversarios", "Álbum 2", 37, 335, 275, 108, "tl", "ButtonPurple", I + "InimigoAlbum.png", "Chefes Derrotados")
	_pack(r, "res://SCENES/screens/menu.tscn")

func _settings() -> void:
	var r := _screen("Settings", "settings", "settings", S.Id.SETTINGS)
	_img(r, r, "Background", E + "background.png")
	_topbar(r, "Configurações", false)
	_btn(r, r, "ToggleSfx", "Efeitos de Áudio", 30, 150, 300, 140, "tl", "ButtonCream", "", "", TOGGLE)
	_btn(r, r, "ToggleMusic", "Música", 360, 150, 300, 140, "tl", "ButtonCream", "", "", TOGGLE)
	_btn(r, r, "BtnControles", "Controles", 690, 150, 300, 140, "tl", "ButtonOrange")
	_btn(r, r, "BtnDocumentos", "Documentos", 30, 330, 300, 90, "tl", "ButtonBlue")
	_btn(r, r, "BtnTermos", "Termos de Uso", 360, 330, 300, 90, "tl", "ButtonPurple")
	_btn(r, r, "BtnRedes", "Redes Sociais", 690, 330, 300, 90, "tl", "ButtonGreen")
	_pack(r, "res://SCENES/screens/settings.tscn")

func _info() -> void:
	var r := _screen("InfoPopup", "info_popup", "info", S.Id.INFO, true)
	_panel(r, r, "Dim", "PanelDim", 0, 0, 0, 0, "full", true)
	var box := _panel(r, r, "Box", "PanelWood", 0, 0, 640, 360, "c")
	_lbl(box, r, "TitleLabel", "Título", 0, 22, 560, 60, "tc", "LabelTitle", true)
	var body := _lbl(box, r, "BodyLabel", "Texto", 0, 95, 540, 150, "tc", "", true, 24)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_btn(box, r, "BtnFechar", "Fechar", 0, 22, 240, 70, "bc")
	_pack(r, "res://SCENES/screens/info_popup.tscn")

func _album_scene(node_name: String, id: int, kind: int, path: String) -> void:
	var r := _screen(node_name, "album", "album", id)
	r.set("kind", kind)
	_img(r, r, "Background", E + "background.png")
	_topbar(r, "Coleção")
	var vp := Control.new()
	vp.clip_contents = true
	vp.mouse_filter = Control.MOUSE_FILTER_STOP
	_add(r, vp, "CardsViewport", r, true)
	_place(vp, 0, 122, 1020, 310, "tl")
	var pages := Control.new()
	pages.mouse_filter = Control.MOUSE_FILTER_PASS
	_add(vp, pages, "Pages", r, true)
	pages.position = Vector2.ZERO
	pages.size = Vector2(1020, 310)
	var dots := Control.new()
	dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(r, dots, "Dots", r, true)
	_place(dots, 0, 480, 1020, 16, "tl")
	_btn(r, r, "BtnPrev", "", 330, 448, 90, 62, "tl", "ButtonBlue", I + "Voltar.png")
	var next := _btn(r, r, "BtnNext", "", 600, 448, 90, 62, "tl", "ButtonBlue", I + "Voltar.png")
	next.set("icon_flip", true)
	_pack(r, path)

func _album() -> void:
	_album_scene("Album", S.Id.ALBUM_ALIADOS, 0, "res://SCENES/screens/album.tscn")

func _save_screen() -> void:
	var r := _screen("Save", "save", "save", S.Id.SAVE)
	var bg := _img(r, r, "Background", E + "main.png")
	bg.modulate = Color(0.75, 0.75, 0.75)
	_lbl(r, r, "TitleLabel", "Escolher Arquivo", 0, 22, 560, 60, "tc", "LabelTitle")
	_btn(r, r, "BtnVoltar", "", 14, 14, 90, 72, "tl", "ButtonOrange", I + "Voltar.png")
	_btn(r, r, "BtnHome", "", 14, 14, 90, 72, "tr", "ButtonOrange", I + "House.png")
	for i in 3:
		_btn(r, r, "Slot%d" % i, "Arquivo %d" % (i + 1), -45, 125 + i * 130, 570, 110, "tc", "ButtonWood", "", "Vazio")
		_btn(r, r, "Delete%d" % i, "Apagar", 330, 150 + i * 130, 150, 60, "tc", "ButtonRed")
	_pack(r, "res://SCENES/screens/save.tscn")

func _loading() -> void:
	var r := _screen("Loading", "loading", "loading", S.Id.LOADING)
	_img(r, r, "Background", E + "background.png")
	_lbl(r, r, "TipLabel", "Dica", 0, 20, 860, 120, "c", "", true, 26)
	_lbl(r, r, "StatusLabel", "Carregando ...", 0, 75, 500, 34, "bc", "", true, 20)
	var bar := ProgressBar.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(r, bar, "LoadBar", r, true)
	_place(bar, 0, 35, 340, 30, "bc")
	_pack(r, "res://SCENES/screens/loading.tscn")

func _hud() -> void:
	var r := _screen("HUD", "hud", "hud", S.Id.HUD)
	var bg := _img(r, r, "Background", E + "main.png")
	bg.modulate = Color(0.9, 0.9, 0.9)
	# vidas (placeholder: icon.svg tingido; o front troca pelo ícone do sapo)
	for i in 3:
		var life := _img(r, r, "Life%d" % (i + 1), "res://icon.svg", TextureRect.STRETCH_KEEP_ASPECT_CENTERED, true)
		_place(life, 14 + i * 62, 12, 56, 56, "tl")
		life.modulate = Color(0.4, 1, 0.4)
	_lbl(r, r, "InsectLabel", "0/10", 14, 74, 110, 36, "tl", "", true)
	var bar := ProgressBar.new()
	bar.theme_type_variation = "ProgressBarSmall"
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(r, bar, "InsectBar", r, true)
	_place(bar, 14, 114, 190, 18, "tl")
	_btn(r, r, "BtnPause", "", 14, 14, 76, 76, "tr", "ButtonOrange", I + "Gear.png")
	var joy := Control.new()
	joy.set_script(load("res://SCRIPTS/components/virtual_joystick.gd"))
	_add(r, joy, "Joystick", r, true)
	_place(joy, 30, 30, 170, 170, "bl")
	_btn(r, r, "BtnTongue", "Língua", 20, 30, 120, 120, "br", "ButtonRed")
	_btn(r, r, "BtnJump", "Pular", 150, 70, 120, 120, "br", "ButtonGreen")
	var dbg := Control.new()
	dbg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(r, dbg, "DebugBar", r, true)
	_place(dbg, 0, 14, 380, 60, "tc")
	_btn(dbg, r, "BtnDebugInsect", "+ Inseto", 0, 0, 180, 56, "tl", "ButtonBlue")
	_btn(dbg, r, "BtnDebugLife", "- Vida", 200, 0, 180, 56, "tl", "ButtonRed")
	_pack(r, "res://SCENES/screens/hud.tscn")

func _pause() -> void:
	var r := _screen("Pause", "pause", "pause", S.Id.PAUSE, true)
	_panel(r, r, "Dim", "PanelDim", 0, 0, 0, 0, "full", true)
	var box := _panel(r, r, "Box", "PanelWood", 0, 0, 800, 390, "c")
	_lbl(box, r, "PauseTitle", "Pause", 40, 22, 300, 56, "tl", "LabelTitle")
	_btn(box, r, "BtnContinuar", "Continuar", 40, 92, 300, 60, "tl")
	_btn(box, r, "BtnConfig", "Configurações", 40, 162, 300, 60, "tl", "ButtonBlue", I + "Gear.png")
	_btn(box, r, "BtnReiniciar", "Reiniciar", 40, 232, 300, 60, "tl", "ButtonOrange")
	_btn(box, r, "BtnSair", "Sair", 40, 302, 300, 60, "tl", "ButtonRed")
	_lbl(box, r, "ProgressTitle", "Progresso", 420, 22, 340, 56, "tl", "LabelTitle")
	_lbl(box, r, "ProgressLabel", "0/10 insetos", 420, 120, 340, 44, "tl", "", true)
	var bar := ProgressBar.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(box, bar, "ProgressBar", r, true)
	_place(bar, 440, 180, 300, 30, "tl")
	_pack(r, "res://SCENES/screens/pause.tscn")

func _result() -> void:
	var r := _screen("Result", "result", "result", S.Id.VITORIA)
	_img(r, r, "Background", E + "main.png", TextureRect.STRETCH_KEEP_ASPECT_COVERED, true)
	_lbl(r, r, "TitleLabel", "Vitória!", 0, -120, 900, 150, "c", "LabelResultWin", true)
	_lbl(r, r, "InsectsLabel", "0/10 insetos", 0, -10, 600, 50, "c", "", true)
	_btn(r, r, "BtnRepetir", "Jogar de novo", -170, 100, 300, 90, "c", "")
	_btn(r, r, "BtnMenu", "Menu", 170, 100, 300, 90, "c", "ButtonPurple", I + "House.png")
	_pack(r, "res://SCENES/screens/result.tscn")

# ----------------------------------------------------------------------------
# MAIN
# ----------------------------------------------------------------------------
func _inst(root: Node, scene: String, node_name: String, props := {}) -> void:
	var n: Node = load(scene).instantiate()
	_add(root, n, node_name, root)
	for k in props:
		n.set(k, props[k])

func _main() -> void:
	var r := Control.new()
	r.name = "Main"
	r.set_script(load("res://main.gd"))
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.theme = load("res://THEMES/base.tres")
	var d := "res://SCENES/screens/"
	_inst(r, d + "start_loading.tscn", "StartLoading")
	_inst(r, d + "menu.tscn", "Menu")
	_inst(r, d + "settings.tscn", "Settings")
	_inst(r, d + "album.tscn", "AlbumAliados", {"state_id": S.Id.ALBUM_ALIADOS, "kind": 0})
	_inst(r, d + "album.tscn", "AlbumAdversarios", {"state_id": S.Id.ALBUM_ADVERSARIOS, "kind": 1})
	_inst(r, d + "save.tscn", "Save")
	_inst(r, d + "loading.tscn", "Loading")
	_inst(r, d + "hud.tscn", "HUD")
	_inst(r, d + "result.tscn", "Vitoria", {"state_id": S.Id.VITORIA, "won": true})
	_inst(r, d + "result.tscn", "Derrota", {"state_id": S.Id.DERROTA, "won": false})
	_inst(r, d + "pause.tscn", "Pause")
	_inst(r, d + "info_popup.tscn", "InfoPopup")
	_pack(r, "res://main.tscn")
