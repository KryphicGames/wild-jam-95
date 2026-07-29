class_name RelicSwapView
extends Control

signal replacement_chosen(relic_id: String)

const RELIC_TILE := preload("res://components/relic_selection_tile.tscn")

@onready var incoming_title: Label = $Center/Panel/Margin/Layout/IncomingTitle
@onready var incoming_description: Label = $Center/Panel/Margin/Layout/IncomingDescription
@onready var current_relics: HBoxContainer = $Center/Panel/Margin/Layout/CurrentRelics
@onready var confirm_button: Button = $Center/Panel/Margin/Layout/Actions/Confirm
@onready var keep_button: Button = $Center/Panel/Margin/Layout/Actions/KeepCurrent

var _tiles: Array = []
var _selected_relic_id := ""


func _ready() -> void:
	confirm_button.pressed.connect(_confirm_replacement)
	keep_button.pressed.connect(_keep_current_relics)


func choose_replacement(
	new_relic: Dictionary,
	active_relics: Array[Dictionary]
) -> String:
	_selected_relic_id = ""
	confirm_button.disabled = true
	confirm_button.text = "Choose a Relic to Replace"
	incoming_title.text = "Equip " + str(new_relic.get("title", "New Relic")) + "?"
	incoming_description.text = (
		str(new_relic.get("description", ""))
		+ "\n\nIt is permanently unlocked, even if you keep your current relics."
	)
	_build_current_relics(active_relics)
	show()
	if !_tiles.is_empty():
		_tiles[0].grab_focus()
	else:
		keep_button.grab_focus()
	var chosen_id: String = await replacement_chosen
	hide()
	_clear_tiles()
	return chosen_id


func _unhandled_input(event: InputEvent) -> void:
	if visible && event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_keep_current_relics()


func _build_current_relics(active_relics: Array[Dictionary]) -> void:
	_clear_tiles()
	for relic in active_relics:
		var tile := RELIC_TILE.instantiate()
		tile.custom_minimum_size = Vector2(300, 130)
		tile.selection_changed.connect(_on_relic_selected)
		current_relics.add_child(tile)
		tile.present(relic)
		_tiles.append(tile)


func _on_relic_selected(relic_id: String, is_selected: bool) -> void:
	if !is_selected:
		if relic_id == _selected_relic_id:
			_selected_relic_id = ""
			confirm_button.disabled = true
			confirm_button.text = "Choose a Relic to Replace"
		return
	_selected_relic_id = relic_id
	for tile in _tiles:
		tile.set_selected(tile.get_relic_id() == relic_id)
	confirm_button.disabled = false
	var definition := RelicManager.get_definition(relic_id)
	confirm_button.text = "Replace " + str(definition.get("title", "Selected Relic"))


func _confirm_replacement() -> void:
	if !_selected_relic_id.is_empty():
		replacement_chosen.emit(_selected_relic_id)


func _keep_current_relics() -> void:
	replacement_chosen.emit("")


func _clear_tiles() -> void:
	_tiles.clear()
	for child in current_relics.get_children():
		child.free()
