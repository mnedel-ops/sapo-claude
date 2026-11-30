class_name GameData
extends RefCounted
## Dados globais do jogo (estáticos): configurações, 3 slots de save, álbuns e estado da partida.
## Persistência em user://frantic_frog.cfg (ConfigFile).

const SAVE_PATH := "user://frantic_frog.cfg"
const SLOT_COUNT := 3
const MAX_LIVES := 3
const TARGET_INSECTS := 10

# --- configurações ---
static var sfx_on := true
static var music_on := true

# --- saves: {} = slot vazio; senão {"insects": int, "wins": int} ---
static var slots: Array[Dictionary] = [{}, {}, {}]
static var current_slot := -1

# --- álbuns (índices desbloqueados) ---
static var allies_unlocked: Array[int] = []
static var enemies_unlocked: Array[int] = []

# --- partida atual ---
static var run_insects := 0
static var run_lives := MAX_LIVES

# ----------------------------------------------------------------------------
# Persistência
# ----------------------------------------------------------------------------
static func load_all() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	sfx_on = cfg.get_value("audio", "sfx", true)
	music_on = cfg.get_value("audio", "music", true)
	for i in SLOT_COUNT:
		slots[i] = cfg.get_value("slots", str(i), {})
	allies_unlocked.assign(cfg.get_value("album", "allies", []))
	enemies_unlocked.assign(cfg.get_value("album", "enemies", []))

static func save_all() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "sfx", sfx_on)
	cfg.set_value("audio", "music", music_on)
	for i in SLOT_COUNT:
		cfg.set_value("slots", str(i), slots[i])
	cfg.set_value("album", "allies", allies_unlocked)
	cfg.set_value("album", "enemies", enemies_unlocked)
	cfg.save(SAVE_PATH)

# ----------------------------------------------------------------------------
# Áudio (cria os barramentos Music/SFX se o projeto ainda não tiver)
# ----------------------------------------------------------------------------
static func apply_audio() -> void:
	_set_bus_mute("SFX", not sfx_on)
	_set_bus_mute("Music", not music_on)

static func _set_bus_mute(bus_name: String, muted: bool) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		AudioServer.add_bus()
		idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, "Master")
	AudioServer.set_bus_mute(idx, muted)

# ----------------------------------------------------------------------------
# Slots
# ----------------------------------------------------------------------------
static func slot_used(i: int) -> bool:
	return not slots[i].is_empty()

static func slot_title(i: int) -> String:
	return "Arquivo %d" % (i + 1)

static func slot_summary(i: int) -> String:
	if not slot_used(i):
		return "Vazio"
	var s := slots[i]
	return "%d/%d insetos  •  %d vitórias" % [s.get("insects", 0), TARGET_INSECTS, s.get("wins", 0)]

static func delete_slot(i: int) -> void:
	slots[i] = {}
	if current_slot == i:
		current_slot = -1
	save_all()

# ----------------------------------------------------------------------------
# Partida
# ----------------------------------------------------------------------------
## Começa (ou continua) uma partida no slot. Slot vazio vira um novo jogo.
static func start_run(slot: int) -> void:
	if slot >= 0:
		current_slot = slot
		if not slot_used(slot):
			slots[slot] = {"insects": 0, "wins": 0}
			save_all()
	run_insects = 0
	run_lives = MAX_LIVES

## Coleta um inseto. Retorna true se atingiu a meta (vitória).
static func collect_insect() -> bool:
	run_insects = mini(run_insects + 1, TARGET_INSECTS)
	_unlock(allies_unlocked, run_insects - 1)
	_record_progress()
	return run_insects >= TARGET_INSECTS

## Perde uma vida. Retorna true se acabaram as vidas (derrota).
static func lose_life() -> bool:
	run_lives = maxi(run_lives - 1, 0)
	return run_lives <= 0

static func finish_run(won: bool) -> void:
	_record_progress()
	if won and current_slot >= 0 and slot_used(current_slot):
		var s := slots[current_slot]
		s["wins"] = s.get("wins", 0) + 1
		_unlock(enemies_unlocked, s["wins"] - 1)
	save_all()

static func _record_progress() -> void:
	if current_slot >= 0 and slot_used(current_slot):
		var s := slots[current_slot]
		s["insects"] = maxi(s.get("insects", 0), run_insects)
	save_all()

static func _unlock(list: Array[int], index: int) -> void:
	if index >= 0 and not list.has(index):
		list.append(index)
