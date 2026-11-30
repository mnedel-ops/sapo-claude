extends Screen
## Tela de carregamento entre estados.
## data = {"next": UIState.Id, "next_data": Dictionary, "resources": Array[String]}
## Se "resources" vier preenchido, a barra segue o carregamento real (ResourceLoader threaded).

const MIN_TIME := 1.2
const TIPS: Array[String] = [
	"Recicle papel, plástico, vidro e metal.\nPreserve o meio ambiente!",
	"Quem pensa no amanhã começa hoje,\nreciclando o que sobra e repensando o que consome!",
	"Insetos são importantes\npara o equilíbrio da floresta!",
]

@onready var _bar: ProgressBar = %LoadBar
@onready var _status: Label = %StatusLabel
@onready var _tip: Label = %TipLabel

var _next: UIState.Id = UIState.Id.HUD
var _next_data: Dictionary = {}
var _resources: Array = []
var _elapsed := 0.0
var _active := false


func on_enter(data: Dictionary = {}) -> void:
	_next = data.get("next", UIState.Id.HUD)
	_next_data = data.get("next_data", {})
	_resources = data.get("resources", [])
	for path: String in _resources:
		ResourceLoader.load_threaded_request(path)
	_elapsed = 0.0
	_bar.value = 0.0
	_tip.text = TIPS.pick_random()
	_status.text = "Carregando ..."
	_active = true


func on_exit() -> void:
	_active = false


func on_back() -> void:
	pass   # não dá para cancelar o loading


func _process(delta: float) -> void:
	if not _active:
		return
	_elapsed += delta
	var shown := minf(_real_progress(), _elapsed / MIN_TIME)
	_bar.value = move_toward(_bar.value, shown * 100.0, delta * 220.0)
	if shown >= 1.0 and _bar.value >= 99.9:
		_active = false
		go(_next, _next_data)


func _real_progress() -> float:
	if _resources.is_empty():
		return 1.0
	var total := 0.0
	for path: String in _resources:
		var progress: Array = []
		var status := ResourceLoader.load_threaded_get_status(path, progress)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			total += 1.0
		elif status == ResourceLoader.THREAD_LOAD_IN_PROGRESS and not progress.is_empty():
			total += progress[0]
	return total / _resources.size()
