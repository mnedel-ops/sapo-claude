class_name AlbumCard
extends Control
## Carta do álbum. Nós: Frame (Panel) · Art (TextureRect) · NameLabel · DescLabel · Lock (Label "?").

const COLORS := [&"PanelCardOrange", &"PanelCardGreen", &"PanelCardBlue", &"PanelCardPurple"]

@onready var _frame: Panel = $Frame
@onready var _art: TextureRect = $Art
@onready var _name: Label = $NameLabel
@onready var _desc: Label = $DescLabel
@onready var _lock: Label = $Lock

## entry = {"name": String, "desc": String}; color_index escolhe a variação do Theme.
func setup(entry: Dictionary, icon: Texture2D, color_index: int, unlocked: bool) -> void:
	_frame.theme_type_variation = COLORS[color_index % COLORS.size()]
	_art.texture = icon
	_name.text = entry.get("name", "???") if unlocked else "???"
	_desc.text = entry.get("desc", "") if unlocked else "Ainda não descoberto."
	_art.modulate = Color.WHITE if unlocked else Color(0, 0, 0, 0.55)
	_lock.visible = not unlocked
