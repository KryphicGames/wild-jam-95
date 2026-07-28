class_name UnlockCelebrationView
extends Control

const UNLOCK_SFX := "res://assets/audio/sounds/upgrades/Upgrade.wav"

@onready var panel: PanelContainer = $Center/Panel
@onready var category_label: Label = $Center/Panel/Margin/Layout/Category
@onready var title_label: Label = $Center/Panel/Margin/Layout/Title
@onready var artwork: HeroPortraitView = $Center/Panel/Margin/Layout/ArtworkFrame/Artwork
@onready var artwork_placeholder: Label = $Center/Panel/Margin/Layout/ArtworkFrame/Placeholder
@onready var message_label: Label = $Center/Panel/Margin/Layout/Message
@onready var description_label: Label = $Center/Panel/Margin/Layout/Description
@onready var progress_label: Label = $Center/Panel/Margin/Layout/Progress
@onready var continue_button: Button = $Center/Panel/Margin/Layout/Continue


func present_unlocks(unlocks: Array[Dictionary]) -> void:
	if unlocks.is_empty():
		return

	show()
	for index in range(unlocks.size()):
		_present_unlock(unlocks[index], index + 1, unlocks.size())
		await _reveal_panel()
		continue_button.grab_focus()
		await continue_button.pressed
	hide()


func _present_unlock(unlock: Dictionary, position: int, total: int) -> void:
	category_label.text = str(unlock.get("category", "NEW DISCOVERY"))
	title_label.text = str(unlock.get("title", "Unknown Discovery"))
	message_label.text = str(unlock.get("message", "A new path has opened."))
	description_label.text = str(unlock.get("description", ""))
	progress_label.text = str(position) + " of " + str(total) if total > 1 else ""
	progress_label.visible = total > 1
	continue_button.text = "Continue" if position == total else "View Next Unlock"
	_set_artwork(unlock)


func _set_artwork(unlock: Dictionary) -> void:
	if str(unlock.get("image", "")).is_empty():
		artwork.clear()
		artwork_placeholder.show()
		return
	artwork.present(unlock)
	artwork_placeholder.visible = artwork.texture == null


func _reveal_panel() -> void:
	AudioManager.play(UNLOCK_SFX, AudioManager.Audio.UI, -8.0)
	panel.modulate = Color.WHITE
	panel.scale = Vector2.ONE
	if SettingsManager.settings.reduced_motion:
		return

	panel.modulate.a = 0.0
	panel.scale = Vector2(0.94, 0.94)
	var reveal := create_tween()
	reveal.set_parallel(true)
	reveal.set_trans(Tween.TRANS_BACK)
	reveal.set_ease(Tween.EASE_OUT)
	reveal.tween_property(
		panel,
		"scale",
		Vector2.ONE,
		SettingsManager.get_motion_duration(0.28)
	)
	reveal.tween_property(
		panel,
		"modulate:a",
		1.0,
		SettingsManager.get_motion_duration(0.2)
	)
	await reveal.finished
