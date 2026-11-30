extends SceneTree

func _init() -> void:
	var m: StateManager = load("res://main.tscn").instantiate()
	root.add_child(m)
	await _wait(m)
	_check(m, UIState.Id.START_LOADING)
	await create_timer(2.8).timeout
	# tap to start
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	m.get_node("StartLoading")._gui_input(ev)
	await _wait(m)
	_check(m, UIState.Id.MENU)
	# menu buttons
	m.get_node("Menu/%BtnConfig").pressed.emit()
	await _wait(m); _check(m, UIState.Id.SETTINGS)
	m.get_node("Settings/%BtnControles").pressed.emit()
	await _wait(m); _check(m, UIState.Id.INFO)
	print("info title: ", m.get_node("InfoPopup/%TitleLabel").text, " settings visible under: ", m.get_node("Settings").visible)
	m.get_node("InfoPopup/%BtnFechar").pressed.emit()
	await _wait(m); _check(m, UIState.Id.SETTINGS)
	m.get_node("Settings/%ToggleSfx").button_pressed = false
	print("sfx_on=", GameData.sfx_on)
	m.get_node("Settings/%BtnVoltar").pressed.emit()
	await _wait(m); _check(m, UIState.Id.MENU)
	m.get_node("Menu/%BtnAliados").pressed.emit()
	await _wait(m); _check(m, UIState.Id.ALBUM_ALIADOS)
	print("cards: ", m.get_node("AlbumAliados/%Pages").get_child_count())
	m.get_node("AlbumAliados/%BtnNext").pressed.emit()
	await create_timer(0.5).timeout
	print("pages x: ", m.get_node("AlbumAliados/%Pages").position.x)
	m.get_node("AlbumAliados/%BtnMenu").pressed.emit()
	await _wait(m); _check(m, UIState.Id.MENU)
	m.get_node("Menu/%BtnJogar").pressed.emit()
	await _wait(m); _check(m, UIState.Id.SAVE)
	m.get_node("Save/%Slot0").pressed.emit()
	await create_timer(2.0).timeout
	_check(m, UIState.Id.HUD)
	print("history: ", m.history())
	m.get_node("HUD/%BtnDebugInsect").pressed.emit()
	m.get_node("HUD/%BtnPause").pressed.emit()
	await _wait(m); _check(m, UIState.Id.PAUSE)
	print("paused tree: ", paused, " hud visible under pause: ", m.get_node("HUD").visible, " bar: ", m.get_node("Pause/%ProgressBar").value)
	m.get_node("Pause/%BtnConfig").pressed.emit()
	await _wait(m); _check(m, UIState.Id.SETTINGS)
	print("hud visible: ", m.get_node("HUD").visible, " paused: ", paused, " hist: ", m.history())
	m.get_node("Settings/%BtnVoltar").pressed.emit()
	await _wait(m); _check(m, UIState.Id.PAUSE)
	print("hud visible: ", m.get_node("HUD").visible)
	m.get_node("Pause/%BtnContinuar").pressed.emit()
	await _wait(m); _check(m, UIState.Id.HUD)
	print("paused: ", paused, " insects kept: ", GameData.run_insects)
	for i in 3:
		m.get_node("HUD/%BtnDebugLife").pressed.emit()
	await _wait(m); _check(m, UIState.Id.DERROTA)
	m.get_node("Derrota/%BtnRepetir").pressed.emit()
	await create_timer(2.0).timeout
	_check(m, UIState.Id.HUD)
	for i in 10:
		m.get_node("HUD/%BtnDebugInsect").pressed.emit()
	await _wait(m); _check(m, UIState.Id.VITORIA)
	print("slot: ", GameData.slots[0], " enemies: ", GameData.enemies_unlocked)
	m.get_node("Vitoria/%BtnMenu").pressed.emit()
	await _wait(m); _check(m, UIState.Id.MENU)
	print("invalid go: ", await m.go(UIState.Id.HUD))
	quit()

func _wait(m: StateManager) -> void:
	await create_timer(0.7).timeout

func _check(m: StateManager, want: UIState.Id) -> void:
	print(("OK   " if m.state == want else "FAIL ") + UIState.name_of(m.state) + " (want " + UIState.name_of(want) + ")")
