class_name Screen
extends Control
## Base de toda tela. Cada tela é um Control (sem Containers) filho do StateManager.
## A tela NUNCA muda de estado sozinha: ela pede via signals/helpers e o StateManager decide.

signal navigate(target: UIState.Id, data: Dictionary, mode: UIState.Mode)
signal back_requested
signal home_requested
signal quit_requested

## Estado que esta tela representa.
@export var state_id: UIState.Id = UIState.Id.MENU
## Overlay = a tela anterior continua visível por baixo (ex.: Pause, Info).
@export var overlay := false

## Chamado quando a tela passa a ser a ativa. `data` vem de quem navegou.
## data["resume"] == true quando a tela volta de um overlay (não reiniciar a partida).
func on_enter(_data: Dictionary = {}) -> void:
	pass

## Chamado quando a tela deixa de ser a ativa (e vai ser escondida).
func on_exit() -> void:
	pass

## Botão voltar do Android / tecla ESC. Padrão: voltar no histórico.
func on_back() -> void:
	back_requested.emit()

# --- helpers para as telas ---------------------------------------------------
func go(target: UIState.Id, data: Dictionary = {}, mode: UIState.Mode = UIState.Mode.PUSH) -> void:
	navigate.emit(target, data, mode)

func go_back() -> void:
	back_requested.emit()

func go_home() -> void:
	home_requested.emit()

func quit_game() -> void:
	quit_requested.emit()
