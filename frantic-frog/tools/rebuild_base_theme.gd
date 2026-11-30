extends SceneTree
## Recria THEMES/base.tres juntando os asset_*.tres. Rode depois de editar um asset:
##   godot --headless --path . --script tools/rebuild_base_theme.gd
## O base.tres é o Theme do nó raiz (main). Os section_*.tres, nas telas, sobrescrevem por cima.

const ASSETS := ["asset_button", "asset_label", "asset_progress", "asset_panel"]

func _init() -> void:
	run()
	quit()

func run() -> void:
	var base := Theme.new()
	for a in ASSETS:
		base.merge_with(load("res://THEMES/%s.tres" % a))
	var err := ResourceSaver.save(base, "res://THEMES/base.tres")
	assert(err == OK, "falha ao salvar base.tres")
