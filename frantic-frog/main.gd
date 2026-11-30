class_name StateManager
extends Control
## Máquina de estados da UI. Nó raiz da cena principal (Control, sem Containers).
##
## - Cada filho que herda de Screen é registrado pelo seu `state_id`.
## - Todas as mudanças passam por go(): valida a tabela de transições (UIState),
##   mantém o histórico para "Voltar", faz fade e controla pause da árvore.
## - Overlays (Pause, Info) deixam a tela de baixo visível e preservam a partida.

signal transition_started(from: UIState.Id, to: UIState.Id)
signal state_changed(previous: UIState.Id, current: UIState.Id)

const FADE_OUT := 0.12
const FADE_IN := 0.2

var state: UIState.Id = UIState.Id.START_LOADING
var last_state: UIState.Id = UIState.Id.START_LOADING

var _screens: Dictionary = {}          # UIState.Id -> Screen
var _history: Array[UIState.Id] = []   # pilha do "Voltar"
var _busy := false
var _started := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # a UI de pause precisa funcionar com a árvore pausada
	GameData.load_all()
	GameData.apply_audio()
	for child in get_children():
		if child is Screen:
			_register(child)
		if child is CanvasItem:
			child.visible = false
	go(UIState.Id.START_LOADING)


func _register(screen: Screen) -> void:
	if _screens.has(screen.state_id):
		push_error("StateManager: estado duplicado %s" % UIState.name_of(screen.state_id))
		return
	_screens[screen.state_id] = screen
	screen.navigate.connect(go)
	screen.back_requested.connect(back)
	screen.home_requested.connect(go_home)
	screen.quit_requested.connect(quit_game)


# ----------------------------------------------------------------------------
# API pública
# ----------------------------------------------------------------------------
func current_screen() -> Screen:
	return _screens.get(state)

func history() -> Array[UIState.Id]:
	return _history.duplicate()

## Muda de estado. Retorna true se a transição foi aceita.
func go(target: UIState.Id, data: Dictionary = {}, mode: UIState.Mode = UIState.Mode.PUSH) -> bool:
	if _busy:
		return false
	if _started and target == state:
		return false
	if _started and not UIState.can_go(state, target):
		push_warning("StateManager: transição inválida %s -> %s" % [UIState.name_of(state), UIState.name_of(target)])
		return false
	if not _screens.has(target):
		push_error("StateManager: sem tela para %s" % UIState.name_of(target))
		return false

	_busy = true
	var from := state
	var from_screen: Screen = _screens.get(from) if _started else null
	var to_screen: Screen = _screens[target]
	transition_started.emit(from, target)

	# "resume": voltando de um overlay para a tela que ele cobria (não reiniciar a partida)
	var data_out := data.duplicate()
	if from_screen and from_screen.overlay and _underlay_for(from) == target:
		data_out["resume"] = true

	_update_history(from, target, mode)
	get_tree().paused = (target == UIState.Id.PAUSE) or _history.has(UIState.Id.PAUSE)

	# o que fica visível por baixo de um overlay
	var under: Screen = null
	if to_screen.overlay:
		var under_id := _underlay_for(target)
		if under_id != -1:
			under = _screens[under_id]

	# 1) some o que não deve ficar
	var fading_out: Array[Screen] = []
	for s: Screen in _screens.values():
		if s.visible and s != to_screen and s != under:
			fading_out.append(s)
	await _fade(fading_out, 0.0, FADE_OUT)
	for s in fading_out:
		s.visible = false
		s.modulate.a = 1.0
	if from_screen and fading_out.has(from_screen):
		from_screen.on_exit()

	# 2) mostra o novo estado (e a tela de baixo, se o overlay estiver sobre uma escondida)
	var fading_in: Array[Screen] = []
	if under and not under.visible:
		under.modulate.a = 0.0
		under.visible = true
		fading_in.append(under)
	if not to_screen.visible:
		to_screen.modulate.a = 0.0
		to_screen.visible = true
		fading_in.append(to_screen)
	move_child(to_screen, get_child_count() - 1)   # overlay sempre por cima
	last_state = from
	state = target
	to_screen.on_enter(data_out)
	await _fade(fading_in, 1.0, FADE_IN)

	_started = true
	_busy = false
	state_changed.emit(from, target)
	return true


## Volta para o estado do topo do histórico.
func back() -> bool:
	if _history.is_empty():
		return false
	return await go(_history.back())


## Vai para o menu principal limpando o histórico.
func go_home() -> bool:
	return await go(UIState.Id.MENU, {}, UIState.Mode.RESET)


func quit_game() -> void:
	GameData.save_all()
	get_tree().paused = false
	get_tree().quit()


# ----------------------------------------------------------------------------
# Entrada global: ESC / botão voltar do Android
# ----------------------------------------------------------------------------
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not _busy:
		var screen := current_screen()
		if screen:
			screen.on_back()
			get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and not _busy:
		var screen := current_screen()
		if screen:
			screen.on_back()


# ----------------------------------------------------------------------------
# Internos
# ----------------------------------------------------------------------------
func _update_history(from: UIState.Id, target: UIState.Id, mode: UIState.Mode) -> void:
	if not _started:
		return
	if mode == UIState.Mode.RESET:
		_history.clear()
		return
	if mode == UIState.Mode.REPLACE:
		return
	# PUSH: se o destino é o topo do histórico, isso é um "voltar" (desempilha)
	if not _history.is_empty() and _history.back() == target:
		_history.pop_back()
	elif not (from in UIState.NO_HISTORY):
		_history.push_back(from)

## Estado (não-overlay) que fica por baixo de `overlay_id`, segundo o histórico.
func _underlay_for(overlay_id: UIState.Id) -> int:
	if not _screens.has(overlay_id) or not _screens[overlay_id].overlay:
		return -1
	for i in range(_history.size() - 1, -1, -1):
		var id := _history[i]
		if not _screens[id].overlay:
			return id
	return -1

func _fade(screens: Array[Screen], to_alpha: float, time: float) -> void:
	if screens.is_empty():
		return
	var tween := create_tween().set_parallel(true)
	for s in screens:
		tween.tween_property(s, "modulate:a", to_alpha, time)
	await tween.finished
