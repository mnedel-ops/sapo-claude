class_name UIState
extends RefCounted
## Definições da máquina de estados da UI: ids, modos de navegação e tabela de transições.

enum Id {
	START_LOADING,
	MENU,
	SETTINGS,
	INFO,
	ALBUM_ALIADOS,
	ALBUM_ADVERSARIOS,
	SAVE,
	LOADING,
	HUD,
	PAUSE,
	VITORIA,
	DERROTA,
}

## Como o histórico (pilha do botão "Voltar") é afetado ao navegar.
enum Mode {
	PUSH,     ## empilha o estado atual; "Voltar" retorna a ele
	REPLACE,  ## troca o estado atual sem empilhar
	RESET,    ## limpa o histórico (ex.: voltar ao menu, reiniciar fase)
}

## Estados que nunca entram no histórico (telas transitórias).
const NO_HISTORY: Array[int] = [Id.START_LOADING, Id.LOADING]

## Transições permitidas. Inclui os destinos de "voltar".
const TRANSITIONS: Dictionary = {
	Id.START_LOADING: [Id.MENU],
	Id.MENU: [Id.SETTINGS, Id.ALBUM_ALIADOS, Id.ALBUM_ADVERSARIOS, Id.SAVE],
	Id.SETTINGS: [Id.MENU, Id.INFO, Id.PAUSE],
	Id.INFO: [Id.SETTINGS],
	Id.ALBUM_ALIADOS: [Id.MENU],
	Id.ALBUM_ADVERSARIOS: [Id.MENU],
	Id.SAVE: [Id.MENU, Id.LOADING],
	Id.LOADING: [Id.HUD],
	Id.HUD: [Id.PAUSE, Id.VITORIA, Id.DERROTA],
	Id.PAUSE: [Id.HUD, Id.SETTINGS, Id.MENU, Id.LOADING],
	Id.VITORIA: [Id.LOADING, Id.MENU],
	Id.DERROTA: [Id.LOADING, Id.MENU],
}

static func can_go(from: Id, to: Id) -> bool:
	return TRANSITIONS.has(from) and to in TRANSITIONS[from]

static func name_of(id: Id) -> String:
	return Id.keys()[id]
