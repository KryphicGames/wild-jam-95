class_name HeroRosterTile
extends Button

signal hero_highlighted(hero_id: String)

@onready var portrait: HeroPortraitView = $Content/Layout/PortraitFrame/Portrait
@onready var portrait_placeholder: Label = $Content/Layout/PortraitFrame/Placeholder
@onready var layout: HBoxContainer = $Content/Layout
@onready var text_container: VBoxContainer = $Content/Layout/Text
@onready var title_label: Label = $Content/Layout/Text/Title
@onready var state_label: Label = $Content/Layout/Text/State

var _hero_id := ""


func _ready() -> void:
	pressed.connect(_request_highlight)
	focus_entered.connect(_request_highlight)


func present(hero: Dictionary, is_unlocked: bool) -> void:
	_hero_id = str(hero.id)
	title_label.text = str(hero.title).trim_prefix("The ")
	state_label.text = "AVAILABLE" if is_unlocked else "LOCKED"
	text_container.visible = is_unlocked
	layout.alignment = (
		BoxContainer.ALIGNMENT_BEGIN
		if is_unlocked
		else BoxContainer.ALIGNMENT_CENTER
	)
	state_label.modulate = (
		Color(0.72, 0.92, 0.62, 1.0)
		if is_unlocked
		else Color(0.72, 0.72, 0.72, 1.0)
	)

	if is_unlocked && !str(hero.get("image", "")).is_empty():
		portrait.present(hero)
		portrait_placeholder.hide()
	else:
		portrait.clear()
		portrait_placeholder.text = "?"
		portrait_placeholder.show()

	modulate = Color.WHITE if is_unlocked else Color(0.58, 0.58, 0.58, 1.0)


func get_hero_id() -> String:
	return _hero_id


func set_highlighted(is_highlighted: bool) -> void:
	set_pressed_no_signal(is_highlighted)


func _request_highlight() -> void:
	if !_hero_id.is_empty():
		hero_highlighted.emit(_hero_id)
