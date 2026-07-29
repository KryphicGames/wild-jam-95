class_name RelicSelectionTile
extends Button

signal selection_changed(relic_id: String, is_selected: bool)

@onready var artwork: TextureRect = $Content/Layout/Artwork
@onready var placeholder: Label = $Content/Layout/Artwork/Placeholder
@onready var title_label: Label = $Content/Layout/Text/Title
@onready var description_label: Label = $Content/Layout/Text/Description

var _relic_id := ""


func _ready() -> void:
	toggled.connect(func(is_selected: bool):
		selection_changed.emit(_relic_id, is_selected)
	)


func present(relic: Dictionary) -> void:
	_relic_id = str(relic.get("id", ""))
	title_label.text = str(relic.get("title", "Unknown Relic"))
	description_label.text = str(relic.get("description", ""))
	tooltip_text = title_label.text + "\n" + description_label.text
	_set_artwork(str(relic.get("image", "")))


func get_relic_id() -> String:
	return _relic_id


func set_selected(is_selected: bool) -> void:
	set_pressed_no_signal(is_selected)


func _set_artwork(image_path: String) -> void:
	if image_path.is_empty():
		artwork.texture = null
		placeholder.show()
		return
	artwork.texture = load(image_path) as Texture2D
	placeholder.visible = artwork.texture == null
