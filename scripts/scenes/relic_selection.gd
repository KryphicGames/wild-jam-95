extends Control

const RELIC_SELECTION_TILE := preload("res://components/relic_selection_tile.tscn")
const GAME_SCENE := "res://scenes/game.tscn"
const HERO_SELECTION_SCENE := "res://scenes/hero_selection.tscn"
const SELECTION_SFX := "res://assets/audio/sounds/ui/positive selection.wav"

@onready var relic_grid: GridContainer = $Content/Center/Panel/Margin/Layout/RelicScroll/RelicGrid
@onready var selection_count: Label = $Content/Center/Panel/Margin/Layout/SelectionCount
@onready var continue_button: Button = $Content/Center/Panel/Margin/Layout/Continue
@onready var back_button: Button = $Content/Center/Panel/Margin/Layout/Header/Back
@onready var fade_rect: ColorRect = $Fade
@onready var fade_player: AnimationPlayer = $Fade/AnimationPlayer

var _relic_tiles: Dictionary = {}
var _selected_relic_ids: Array[String] = []
var _navigation_in_progress := false


func _ready() -> void:
	RelicManager.clear_selection()
	continue_button.pressed.connect(_on_continue_pressed)
	back_button.pressed.connect(_on_back_pressed)
	_build_relic_choices()
	fade_rect.show()
	SettingsManager.play_animation(fade_player, "fade-in")
	var first_tile := _get_first_relic_tile()
	if first_tile != null:
		first_tile.grab_focus()
	else:
		continue_button.grab_focus()
	_update_selection_summary()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") && !_navigation_in_progress:
		get_viewport().set_input_as_handled()
		_on_back_pressed()


func _build_relic_choices() -> void:
	for relic in RelicManager.get_unlocked_definitions():
		var relic_id := str(relic.id)
		var tile := RELIC_SELECTION_TILE.instantiate()
		if tile == null:
			Log.Error("A relic selection tile could not be created.", "RelicSelection")
			continue
		tile.selection_changed.connect(_on_relic_selection_changed)
		relic_grid.add_child(tile)
		tile.present(relic)
		_relic_tiles[relic_id] = tile


func _on_relic_selection_changed(relic_id: String, is_selected: bool) -> void:
	if is_selected:
		if _selected_relic_ids.size() >= RelicManager.MAX_EQUIPPED_RELICS:
			var full_tile = _relic_tiles[relic_id]
			full_tile.set_selected(false)
			return
		if !_selected_relic_ids.has(relic_id):
			_selected_relic_ids.append(relic_id)
	else:
		_selected_relic_ids.erase(relic_id)
	_update_selection_summary()


func _update_selection_summary() -> void:
	var selected_count := _selected_relic_ids.size()
	selection_count.text = (
		str(selected_count) + " / " + str(RelicManager.MAX_EQUIPPED_RELICS)
		+ " relics selected"
	)
	for relic_id in _relic_tiles:
		var tile = _relic_tiles[relic_id]
		tile.disabled = (
			selected_count >= RelicManager.MAX_EQUIPPED_RELICS
			&& !_selected_relic_ids.has(str(relic_id))
		)


func _get_first_relic_tile() -> Button:
	for child in relic_grid.get_children():
		if child is Button:
			return child as Button
	return null


func _on_continue_pressed() -> void:
	if _navigation_in_progress:
		return
	if !RelicManager.select_starting_relics(_selected_relic_ids):
		return
	AudioManager.play(SELECTION_SFX, AudioManager.Audio.UI, -10.0)
	await _change_scene(GAME_SCENE)


func _on_back_pressed() -> void:
	if _navigation_in_progress:
		return
	HeroLoader.clear_selection()
	RelicManager.clear_selection()
	await _change_scene(HERO_SELECTION_SCENE)


func _change_scene(scene_path: String) -> void:
	_navigation_in_progress = true
	continue_button.disabled = true
	back_button.disabled = true
	for tile_value in _relic_tiles.values():
		var tile = tile_value
		tile.disabled = true
	fade_rect.show()
	SettingsManager.play_animation(fade_player, "fade-out")
	await fade_player.animation_finished
	get_tree().change_scene_to_file(scene_path)
