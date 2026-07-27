extends Control

const SETTINGS_SCENE := "res://scenes/settings.tscn"
const HERO_SELECTION_SCENE := "res://scenes/hero_selection.tscn"
const LEGENDS_SCENE := "res://scenes/ending_collection.tscn"

@onready var music_player: AudioStreamPlayer = $Music
@onready var fade_player: AnimationPlayer = $Fade/AnimationPlayer
@onready var fade_rect: ColorRect = $Fade
@onready var play_button: Button = $Contents/Hero/Play
@onready var exit_button: Button = $Contents/Hero/Exit
@onready var exit_confirmation: ConfirmationDialog = $ExitConfirmation


func _ready() -> void:
	exit_button.visible = !OS.has_feature("web")
	fade_rect.show()
	SettingsManager.play_animation(fade_player, "fade-in")
	play_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if OS.has_feature("web") || exit_confirmation.visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_exit_pressed()


func _on_music_finished() -> void:
	music_player.playing = true


func _on_settings_pressed() -> void:
	await _change_scene_with_fade(SETTINGS_SCENE)


func _on_play_pressed() -> void:
	await _change_scene_with_fade(HERO_SELECTION_SCENE)


func _on_legends_pressed() -> void:
	await _change_scene_with_fade(LEGENDS_SCENE)


func _on_exit_pressed() -> void:
	exit_confirmation.popup_centered()


func _on_exit_confirmed() -> void:
	get_tree().quit()


func _change_scene_with_fade(scene_path: String) -> void:
	fade_rect.show()
	SettingsManager.play_animation(fade_player, "fade-out")
	await fade_player.animation_finished
	get_tree().change_scene_to_file(scene_path)
