extends Control

const HERO_ROSTER_TILE := preload("res://components/hero_roster_tile.tscn")
const GAME_SCENE := "res://scenes/game.tscn"
const RELIC_SELECTION_SCENE := "res://scenes/relic_selection.tscn"
const MAIN_MENU_SCENE := "res://scenes/main_menu.tscn"
const HERO_SELECTED_SFX := "res://assets/audio/sounds/ui/positive selection.wav"

@export var logger_prefix := "HeroSelection"

@onready var hero_roster: GridContainer = $Content/Layout/HeroRoster
@onready var roster_progress_label: Label = $Content/Layout/RosterHeader/RosterProgress
@onready var status_label: Label = $Content/Layout/Status
@onready var back_button: Button = $Content/Layout/Header/Back
@onready var begin_button: Button = $Content/Layout/Overview/HeroDetail/Margin/Layout/Begin
@onready var hero_name_label: Label = $Content/Layout/Overview/HeroDetail/Margin/Layout/Name
@onready var portrait: HeroPortraitView = $Content/Layout/Overview/HeroDetail/Margin/Layout/Body/PortraitColumn/PortraitFrame/Portrait
@onready var portrait_placeholder: Label = $Content/Layout/Overview/HeroDetail/Margin/Layout/Body/PortraitColumn/PortraitFrame/PortraitPlaceholder
@onready var stats_label: Label = $Content/Layout/Overview/HeroDetail/Margin/Layout/Body/PortraitColumn/Stats
@onready var description_label: Label = $Content/Layout/Overview/HeroDetail/Margin/Layout/Body/Story/Description
@onready var ability_label: Label = $Content/Layout/Overview/HeroDetail/Margin/Layout/Body/Story/Ability
@onready var drawback_label: Label = $Content/Layout/Overview/HeroDetail/Margin/Layout/Body/Story/Drawback
@onready var unlock_clue_label: Label = $Content/Layout/Overview/HeroDetail/Margin/Layout/Body/Story/UnlockClue
@onready var hero_records_label: Label = $Content/Layout/Overview/Records/Margin/Layout/Heroes
@onready var relic_records_label: Label = $Content/Layout/Overview/Records/Margin/Layout/Relics
@onready var legend_records_label: Label = $Content/Layout/Overview/Records/Margin/Layout/Legends
@onready var fade_rect: ColorRect = $Fade
@onready var fade_player: AnimationPlayer = $Fade/AnimationPlayer

var _heroes_by_id: Dictionary = {}
var _roster_tiles: Array[HeroRosterTile] = []
var _highlighted_hero_id := ""
var _selection_in_progress := false


func _ready() -> void:
	fade_rect.show()
	SettingsManager.play_animation(fade_player, "fade-in")
	back_button.pressed.connect(_on_back_pressed)
	begin_button.pressed.connect(_on_begin_pressed)
	HeroLoader.clear_selection()
	RelicManager.clear_selection()

	if !HeroLoader.load_heroes():
		_show_error("No valid heroes could be loaded.")
		return

	_build_roster(HeroLoader.get_all_heroes())
	_update_records()
	await get_tree().process_frame
	_focus_initial_hero()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") && !_selection_in_progress:
		get_viewport().set_input_as_handled()
		_on_back_pressed()


func _build_roster(heroes: Array[Dictionary]) -> void:
	for hero in heroes:
		var hero_id := str(hero.id)
		var is_unlocked := ProgressionManager.is_hero_unlocked(hero_id)
		_heroes_by_id[hero_id] = hero

		var roster_tile := HERO_ROSTER_TILE.instantiate() as HeroRosterTile
		roster_tile.hero_highlighted.connect(_on_hero_highlighted)
		hero_roster.add_child(roster_tile)
		roster_tile.present(hero, is_unlocked)
		_roster_tiles.append(roster_tile)


func _focus_initial_hero() -> void:
	for roster_tile in _roster_tiles:
		if ProgressionManager.is_hero_unlocked(roster_tile.get_hero_id()):
			roster_tile.grab_focus()
			_on_hero_highlighted(roster_tile.get_hero_id())
			return


func _on_hero_highlighted(hero_id: String) -> void:
	if _selection_in_progress || !_heroes_by_id.has(hero_id):
		return
	_highlighted_hero_id = hero_id
	for roster_tile in _roster_tiles:
		roster_tile.set_highlighted(roster_tile.get_hero_id() == hero_id)
	_present_hero_details(_heroes_by_id[hero_id])


func _present_hero_details(hero: Dictionary) -> void:
	var hero_id := str(hero.id)
	var is_unlocked := ProgressionManager.is_hero_unlocked(hero_id)
	hero_name_label.text = str(hero.title) if is_unlocked else "Unknown Hero"
	begin_button.disabled = !is_unlocked
	begin_button.text = "Begin Journey" if is_unlocked else "Hero Locked"

	if is_unlocked:
		_present_unlocked_hero(hero)
	else:
		_present_locked_hero(hero)


func _present_unlocked_hero(hero: Dictionary) -> void:
	description_label.text = str(hero.description)
	description_label.show()
	ability_label.text = str(hero.ability)
	ability_label.show()
	drawback_label.text = str(hero.drawback)
	drawback_label.show()
	unlock_clue_label.hide()
	stats_label.text = (
		"Gold: " + str(int(hero.starting_stats.gold))
		+ "\nGreed: " + str(int(hero.starting_stats.greed))
		+ "\nPopularity: " + str(int(hero.starting_stats.popularity))
	)
	stats_label.show()

	if str(hero.get("image", "")).is_empty():
		portrait.clear()
		portrait_placeholder.text = "?"
		portrait_placeholder.show()
	else:
		portrait.present(hero)
		portrait_placeholder.hide()


func _present_locked_hero(hero: Dictionary) -> void:
	portrait.clear()
	portrait_placeholder.text = "?"
	portrait_placeholder.show()
	stats_label.hide()
	description_label.hide()
	ability_label.hide()
	drawback_label.hide()
	unlock_clue_label.text = str(hero.unlock_hint)
	unlock_clue_label.show()


func _update_records() -> void:
	var heroes_total := _heroes_by_id.size()
	var heroes_unlocked := 0
	for hero_id in _heroes_by_id:
		if ProgressionManager.is_hero_unlocked(str(hero_id)):
			heroes_unlocked += 1

	var relics_unlocked := ProgressionManager.get_unlocked_relic_ids().size()
	var relics_total := RelicManager.DEFINITIONS.size()
	var ending_definitions := LegendBuilder.new().get_ending_definitions()
	var endings_discovered := EndingCollectionStore.new().get_discovered_count(
		ending_definitions
	)

	hero_records_label.text = (
		"Heroes available\n" + str(heroes_unlocked) + " / " + str(heroes_total)
	)
	relic_records_label.text = (
		"Relics discovered\n" + str(relics_unlocked) + " / " + str(relics_total)
	)
	legend_records_label.text = (
		"Legends recorded\n" + str(endings_discovered)
		+ " / " + str(ending_definitions.size()) + " available"
	)
	roster_progress_label.text = (
		str(heroes_unlocked) + " / " + str(heroes_total) + " available"
	)


func _on_begin_pressed() -> void:
	if _selection_in_progress || _highlighted_hero_id.is_empty():
		return
	if !ProgressionManager.is_hero_unlocked(_highlighted_hero_id):
		return
	if !HeroLoader.select_hero(_highlighted_hero_id):
		_show_error("That hero could not be selected.")
		return

	AudioManager.play(HERO_SELECTED_SFX, AudioManager.Audio.UI, -10.0)
	_selection_in_progress = true
	_set_controls_enabled(false)
	await _fade_to_scene(_get_next_scene())


func _on_back_pressed() -> void:
	if _selection_in_progress:
		return
	_selection_in_progress = true
	HeroLoader.clear_selection()
	RelicManager.clear_selection()
	_set_controls_enabled(false)
	await _fade_to_scene(MAIN_MENU_SCENE)


func _get_next_scene() -> String:
	if !ProgressionManager.get_unlocked_relic_ids().is_empty():
		return RELIC_SELECTION_SCENE
	return GAME_SCENE


func _set_controls_enabled(enabled: bool) -> void:
	back_button.disabled = !enabled
	begin_button.disabled = !enabled || !ProgressionManager.is_hero_unlocked(
		_highlighted_hero_id
	)
	for roster_tile in _roster_tiles:
		roster_tile.disabled = !enabled


func _fade_to_scene(scene_path: String) -> void:
	fade_rect.show()
	SettingsManager.play_animation(fade_player, "fade-out")
	await fade_player.animation_finished
	get_tree().change_scene_to_file(scene_path)


func _show_error(message: String) -> void:
	Log.Error(message, logger_prefix)
	status_label.text = message
	status_label.show()
