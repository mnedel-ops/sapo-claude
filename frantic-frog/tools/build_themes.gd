extends SceneTree
## Gera os Themes de ASSET (THEMES/asset_*.tres) e de SEÇÃO (THEMES/section_*.tres).
## ATENÇÃO: sobrescreve os arquivos. Rode só para recriar do zero:
##   godot --headless --path . --script tools/build_themes.gd
## Depois de editar os asset_*.tres no editor, rode tools/rebuild_base_theme.gd para atualizar base.tres.

const FONT_PATH := "res://ENTITIES/FONT/super-comic-font/SuperComic-qZg62.ttf"
const BLACK := Color(0, 0, 0, 0.9)
const GOLD := Color("ffd34d")
const INK := Color("4a2b12")

func _init() -> void:
	DirAccess.make_dir_recursive_absolute("res://THEMES")
	var button := _asset_button()
	var label := _asset_label()
	var progress := _asset_progress()
	var panel := _asset_panel()
	_save(button, "asset_button")
	_save(label, "asset_label")
	_save(progress, "asset_progress")
	_save(panel, "asset_panel")
	_build_sections()
	var base := Theme.new()
	for a in ["asset_button", "asset_label", "asset_progress", "asset_panel"]:
		base.merge_with(load("res://THEMES/%s.tres" % a))
	_save(base, "base")
	print("themes ok")
	quit()

func _save(theme: Theme, file: String) -> void:
	var err := ResourceSaver.save(theme, "res://THEMES/%s.tres" % file)
	assert(err == OK, "falha ao salvar " + file)

# --- helpers -----------------------------------------------------------------
func _flat(col: Color, radius := 22, border = null, bw := 4, bb := 10, margin := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(radius)
	s.border_color = border if border != null else col.darkened(0.45)
	s.border_width_left = bw
	s.border_width_right = bw
	s.border_width_top = bw
	s.border_width_bottom = bb
	s.set_content_margin_all(margin)
	s.anti_aliasing = true
	return s

func _tex(path: String, region: Rect2, margins: Vector4, expand := 0.0, modulate := Color.WHITE) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load(path)
	s.region_rect = region
	s.texture_margin_left = margins.x
	s.texture_margin_top = margins.y
	s.texture_margin_right = margins.z
	s.texture_margin_bottom = margins.w
	s.expand_margin_left = expand
	s.expand_margin_top = expand
	s.expand_margin_right = expand
	s.expand_margin_bottom = expand
	s.modulate_color = modulate
	return s

func _font() -> FontVariation:
	var f := FontVariation.new()
	f.base_font = load(FONT_PATH)
	f.spacing_glyph = 2
	return f

# --- ASSET: Button -----------------------------------------------------------
func _asset_button() -> Theme:
	var t := Theme.new()
	# padrão: textura botao.png (verde) — mesmo visual do protótipo
	var region := Rect2(29, 29, 121, 121)
	var m := Vector4(30, 20, 30, 20)
	t.set_stylebox("normal", "Button", _tex("res://ENTITIES/botao.png", region, m))
	t.set_stylebox("hover", "Button", _tex("res://ENTITIES/botao.png", region, m, 0, Color(1.12, 1.12, 1.12)))
	t.set_stylebox("pressed", "Button", _tex("res://ENTITIES/botao.png", region, m, 0, Color(0.82, 0.82, 0.82)))
	t.set_stylebox("disabled", "Button", _tex("res://ENTITIES/botao.png", region, m, 0, Color(0.55, 0.55, 0.55)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_font("font", "Button", _font())
	t.set_font_size("font_size", "Button", 28)
	t.set_color("font_color", "Button", Color.WHITE)
	# variações por cor (StyleBoxFlat 3D simulado com borda inferior grossa)
	var variants := {
		"ButtonGreen": Color("5ccb2e"),
		"ButtonBlue": Color("2f8cf0"),
		"ButtonOrange": Color("f29a2e"),
		"ButtonPurple": Color("9b4dd6"),
		"ButtonRed": Color("e5412d"),
		"ButtonWood": Color("a8693a"),
		"ButtonCream": Color("e9cf91"),
	}
	for variant: String in variants:
		var c: Color = variants[variant]
		t.set_type_variation(variant, "Button")
		t.set_stylebox("normal", variant, _flat(c))
		t.set_stylebox("hover", variant, _flat(c.lightened(0.12)))
		t.set_stylebox("pressed", variant, _flat(c.darkened(0.12), 22, null, 4, 4))
		t.set_stylebox("disabled", variant, _flat(Color(0.55, 0.55, 0.55)))
		t.set_stylebox("focus", variant, StyleBoxEmpty.new())
	return t

# --- ASSET: Label ------------------------------------------------------------
func _asset_label() -> Theme:
	var t := Theme.new()
	t.set_font("font", "Label", _font())
	t.set_font_size("font_size", "Label", 28)
	t.set_color("font_color", "Label", Color.WHITE)
	t.set_color("font_outline_color", "Label", BLACK)
	t.set_constant("outline_size", "Label", 8)
	var variations := {
		"LabelTitle": {"size": 48, "color": GOLD, "outline": 10},
		"LabelSmall": {"size": 18, "color": Color.WHITE, "outline": 5},
		"LabelHint": {"size": 16, "color": Color.WHITE, "outline": 5},
		"LabelDark": {"size": 20, "color": INK, "outline": 0},
	}
	for variant: String in variations:
		var v: Dictionary = variations[variant]
		t.set_type_variation(variant, "Label")
		t.set_font_size("font_size", variant, v["size"])
		t.set_color("font_color", variant, v["color"])
		t.set_constant("outline_size", variant, v["outline"])
	return t

# --- ASSET: ProgressBar ------------------------------------------------------
func _asset_progress() -> Theme:
	var t := Theme.new()
	t.set_stylebox("background", "ProgressBar", _tex("res://ENTITIES/barraLoad.png", Rect2(73, 74, 403, 82), Vector4(10, 0, 10, 0), 5.0))
	t.set_stylebox("fill", "ProgressBar", _tex("res://ENTITIES/BarraProgresso.png", Rect2(20, 31, 257, 65), Vector4(12, 0, 12, 0)))
	t.set_font("font", "ProgressBar", _font())
	t.set_font_size("font_size", "ProgressBar", 24)
	t.set_color("font_color", "ProgressBar", Color.WHITE)
	t.set_color("font_outline_color", "ProgressBar", BLACK)
	t.set_constant("outline_size", "ProgressBar", 6)
	# barra pequena (HUD)
	t.set_type_variation("ProgressBarSmall", "ProgressBar")
	t.set_stylebox("background", "ProgressBarSmall", _flat(Color(0.08, 0.1, 0.05, 0.85), 9, Color.BLACK, 2, 2, 0))
	t.set_stylebox("fill", "ProgressBarSmall", _flat(Color("6fe03a"), 9, Color("2d7a12"), 2, 2, 0))
	t.set_font_size("font_size", "ProgressBarSmall", 14)
	t.set_constant("outline_size", "ProgressBarSmall", 4)
	return t

# --- ASSET: Panel (painéis, cartas, interruptor, bolinhas do carrossel) ------
func _asset_panel() -> Theme:
	var t := Theme.new()
	t.set_stylebox("panel", "Panel", _flat(Color("f3e7c0"), 24, Color("8a6a35"), 5, 5, 0))
	var panels := {
		"PanelWood": _flat(Color("b77b45"), 28, Color("5a3416"), 6, 10, 0),
		"PanelCardOrange": _flat(Color("f5b335"), 18, Color("a56a0c"), 5, 8, 0),
		"PanelCardGreen": _flat(Color("86d66f"), 18, Color("367a24"), 5, 8, 0),
		"PanelCardBlue": _flat(Color("6bb9f5"), 18, Color("1f5f9e"), 5, 8, 0),
		"PanelCardPurple": _flat(Color("b684e6"), 18, Color("6a3a9a"), 5, 8, 0),
		"PanelDim": _flat(Color(0, 0, 0, 0.55), 0, Color(0, 0, 0, 0), 0, 0, 0),
		"PanelBar": _flat(Color(0.05, 0.07, 0.04, 0.82), 0, Color(0, 0, 0, 0.6), 0, 4, 0),
		"PanelDot": _flat(Color(1, 1, 1, 0.45), 8, Color(0.3, 0.4, 0.2), 2, 2, 0),
		"PanelDotActive": _flat(Color("6fe03a"), 8, Color("2d7a12"), 2, 2, 0),
		"SwitchTrackOn": _flat(Color("4cc73a"), 20, Color("2b7a1d"), 3, 3, 0),
		"SwitchTrackOff": _flat(Color("8a8a8a"), 20, Color("4a4a4a"), 3, 3, 0),
		"SwitchKnob": _flat(Color.WHITE, 20, Color("777777"), 2, 2, 0),
	}
	for variant: String in panels:
		t.set_type_variation(variant, "Panel")
		t.set_stylebox("panel", variant, panels[variant])
	return t

# --- SEÇÕES: só sobrescrevem o que muda; o resto vem do base.tres -----------
func _section(file: String, fonts: Dictionary) -> void:
	var t := Theme.new()
	for type_name: String in fonts:
		t.set_font_size("font_size", type_name, fonts[type_name])
	_save(t, "section_" + file)

func _build_sections() -> void:
	_section("start_loading", {"Label": 22, "ProgressBar": 20})
	_section("menu", {"Label": 34, "LabelSmall": 22})
	_section("settings", {"Label": 28, "LabelTitle": 40})
	_section("info", {"Label": 26, "LabelTitle": 40})
	_section("album", {"LabelTitle": 34, "LabelDark": 15})
	_section("save", {"Label": 32, "LabelSmall": 20, "LabelTitle": 40})
	_section("loading", {"Label": 24, "ProgressBar": 24})
	_section("hud", {"Label": 30, "LabelSmall": 18})
	_section("pause", {"Label": 26, "LabelTitle": 40})
	# resultado: variações próprias para Vitória/Derrota
	var t := Theme.new()
	t.set_font_size("font_size", "Label", 36)
	for pair in [["LabelResultWin", GOLD], ["LabelResultLose", Color("e5412d")]]:
		t.set_type_variation(pair[0], "Label")
		t.set_font_size("font_size", pair[0], 110)
		t.set_color("font_color", pair[0], pair[1])
		t.set_constant("outline_size", pair[0], 16)
	_save(t, "section_result")
