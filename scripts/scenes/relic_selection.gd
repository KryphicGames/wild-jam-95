extends Control

const GAME_SCENE := "res://scenes/game.tscn"
const HERO_SELECTION_SCENE := "res://scenes/hero_selection.tscn"
const SELECTION_SFX := "res://assets/audio/sounds/ui/positive selection.wav"

@onready var relic_list: VBoxContainer = $Content/Layout/RelicScroll/RelicList
@onready var selection_count: Label = $Content/Layout/SelectionCount
@onready var continue_button: Button = $Content/Layout/Actions/Continue
@onready var back_button: Button = $Content/Layout/Actions/Back
@onready var fade_rect: ColorRect = $Fade
@onready var fade_player: AnimationPlayer = $Fade/AnimationPlayer

var _relic_buttons: Dictionary = {}
var _navigation_in_progress := false


func _ready() -> void:
	RelicManager.clear_selection()
	_build_relic_choices()
	continue_button.pressed.connect(_on_continue_pressed)
	back_button.pressed.connect(_on_back_pressed)
	fade_rect.show()
	SettingsManager.play_animation(fade_player, "fade-in")
	var first_button := _get_first_relic_button()
	if first_button != null:
		first_button.grab_focus()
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
		var button := CheckButton.new()
		button.custom_minimum_size = Vector2(0, 88)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 18)
		button.text = str(relic.title) + "\n" + str(relic.description)
		button.tooltip_text = str(relic.description)
		button.toggled.connect(_on_relic_toggled.bind(relic_id))
		relic_list.add_child(button)
		_relic_buttons[relic_id] = button


func _on_relic_toggled(is_selected: bool, relic_id: String) -> void:
	if !is_selected:
		_update_selection_summary()
		return
	if _get_selected_relic_ids().size() > RelicManager.MAX_STARTING_RELICS:
		var button: CheckButton = _relic_buttons[relic_id]
		button.set_pressed_no_signal(false)
	_update_selection_summary()


func _update_selection_summary() -> void:
	var selected_count := _get_selected_relic_ids().size()
	selection_count.text = (
		str(selected_count) + " / " + str(RelicManager.MAX_STARTING_RELICS)
		+ " relics selected"
	)
	for relic_id in _relic_buttons:
		var button: CheckButton = _relic_buttons[relic_id]
		button.disabled = (
			selected_count >= RelicManager.MAX_STARTING_RELICS
			&& !button.button_pressed
		)


func _get_selected_relic_ids() -> Array[String]:
	var selected_ids: Array[String] = []
	for relic_id in _relic_buttons:
		var button: CheckButton = _relic_buttons[relic_id]
		if button.button_pressed:
			selected_ids.append(str(relic_id))
	return selected_ids


func _get_first_relic_button() -> CheckButton:
	for child in relic_list.get_children():
		if child is CheckButton:
			return child as CheckButton
	return null


func _on_continue_pressed() -> void:
	if _navigation_in_progress:
		return
	if !RelicManager.select_starting_relics(_get_selected_relic_ids()):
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
	fade_rect.show()
	SettingsManager.play_animation(fade_player, "fade-out")
	await fade_player.animation_finished
	get_tree().change_scene_to_file(scene_path)
