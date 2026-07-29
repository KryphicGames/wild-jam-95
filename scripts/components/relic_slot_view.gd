class_name RelicSlotView
extends Button

@export var empty_style: StyleBox
@export var filled_style: StyleBox

@onready var artwork: TextureRect = $Artwork
@onready var placeholder: Label = $Artwork/Placeholder


func present(relic: Dictionary) -> void:
	if relic.is_empty():
		_clear_slot()
		return
	disabled = false
	focus_mode = Control.FOCUS_ALL
	var title := str(relic.get("title", "Unknown Relic"))
	var description := str(relic.get("description", ""))
	var state := "\nUsed for this journey" if bool(relic.get("is_spent", false)) else ""
	tooltip_text = title + "\n" + description + state
	add_theme_stylebox_override("normal", filled_style)
	add_theme_stylebox_override("hover", filled_style)
	add_theme_stylebox_override("focus", filled_style)
	add_theme_stylebox_override("disabled", filled_style)
	_set_artwork(str(relic.get("image", "")))
	modulate = Color(0.68, 0.68, 0.68, 1.0) if bool(relic.get("is_spent", false)) else Color.WHITE


func _clear_slot() -> void:
	disabled = true
	focus_mode = Control.FOCUS_NONE
	tooltip_text = "Empty relic slot"
	add_theme_stylebox_override("normal", empty_style)
	add_theme_stylebox_override("hover", empty_style)
	add_theme_stylebox_override("focus", empty_style)
	add_theme_stylebox_override("disabled", empty_style)
	artwork.texture = null
	placeholder.show()
	modulate = Color(0.62, 0.62, 0.62, 1.0)


func _set_artwork(image_path: String) -> void:
	if image_path.is_empty():
		artwork.texture = null
		placeholder.show()
		return
	artwork.texture = load(image_path) as Texture2D
	placeholder.visible = artwork.texture == null
