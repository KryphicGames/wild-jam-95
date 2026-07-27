extends Control

const MAIN_MENU_SCENE := "res://scenes/main_menu.tscn"
const DISPLAY_CONFIRMATION_SECONDS := 10
const RESOLUTIONS := [
	Vector2i(1152, 648),
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
	Vector2i(2560, 1440)
]

@onready var back_button: Button = $Content/Layout/Header/Back
@onready var tabs: TabContainer = $Content/Layout/Tabs
@onready var master_slider: HSlider = $Content/Layout/Tabs/Audio/Rows/Master/Slider
@onready var master_value: Label = $Content/Layout/Tabs/Audio/Rows/Master/Value
@onready var music_slider: HSlider = $Content/Layout/Tabs/Audio/Rows/Music/Slider
@onready var music_value: Label = $Content/Layout/Tabs/Audio/Rows/Music/Value
@onready var sound_effects_slider: HSlider = $Content/Layout/Tabs/Audio/Rows/SoundEffects/Slider
@onready var sound_effects_value: Label = $Content/Layout/Tabs/Audio/Rows/SoundEffects/Value
@onready var display_mode: OptionButton = $Content/Layout/Tabs/Display/Rows/DisplayMode/Option
@onready var resolution: OptionButton = $Content/Layout/Tabs/Display/Rows/Resolution/Option
@onready var vsync: CheckButton = $Content/Layout/Tabs/Display/Rows/VSync/Check
@onready var apply_display_button: Button = $Content/Layout/Tabs/Display/Rows/ApplyDisplay
@onready var text_size: OptionButton = $Content/Layout/Tabs/Accessibility/Rows/TextSize/Option
@onready var interface_scale: OptionButton = $Content/Layout/Tabs/Accessibility/Rows/InterfaceScale/Option
@onready var reduced_motion: CheckButton = $Content/Layout/Tabs/Accessibility/Rows/ReducedMotion/Check
@onready var animation_speed: OptionButton = $Content/Layout/Tabs/Accessibility/Rows/AnimationSpeed/Option
@onready var reset_button: Button = $Content/Layout/Footer/ResetAll
@onready var reset_progress_button: Button = $Content/Layout/Footer/ResetProgress
@onready var music_player: AudioStreamPlayer = $Music
@onready var fade_player: AnimationPlayer = $Fade/AnimationPlayer
@onready var fade_rect: ColorRect = $Fade
@onready var display_confirmation: ConfirmationDialog = $DisplayConfirmation
@onready var display_countdown: Timer = $DisplayCountdown
@onready var reset_confirmation: ConfirmationDialog = $ResetConfirmation
@onready var progress_reset_confirmation: ConfirmationDialog = $ProgressResetConfirmation

var _syncing_controls := false
var _navigation_in_progress := false
var _display_seconds_remaining := 0
var _previous_display_settings: GameSettings


func _ready() -> void:
	_configure_options()
	_connect_controls()
	_sync_controls_from_settings()
	fade_rect.show()
	SettingsManager.play_animation(fade_player, "fade-in")
	master_slider.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if (
		display_confirmation.visible
		|| reset_confirmation.visible
		|| progress_reset_confirmation.visible
	):
		return
	if event.is_action_pressed("ui_cancel") && !_navigation_in_progress:
		get_viewport().set_input_as_handled()
		_on_back_pressed()


func _configure_options() -> void:
	display_mode.add_item("Windowed", GameSettings.DisplayMode.WINDOWED)
	display_mode.add_item(
		"Borderless Fullscreen",
		GameSettings.DisplayMode.BORDERLESS_FULLSCREEN
	)
	display_mode.add_item(
		"Exclusive Fullscreen",
		GameSettings.DisplayMode.EXCLUSIVE_FULLSCREEN
	)
	for window_resolution in RESOLUTIONS:
		resolution.add_item(
			str(window_resolution.x) + " × " + str(window_resolution.y)
		)
	text_size.add_item("Normal", GameSettings.TextSize.NORMAL)
	text_size.add_item("Large", GameSettings.TextSize.LARGE)
	text_size.add_item("Extra Large", GameSettings.TextSize.EXTRA_LARGE)
	interface_scale.add_item("Compact", GameSettings.InterfaceScale.COMPACT)
	interface_scale.add_item("Standard", GameSettings.InterfaceScale.STANDARD)
	interface_scale.add_item("Large", GameSettings.InterfaceScale.LARGE)
	animation_speed.add_item("Normal", GameSettings.AnimationSpeed.NORMAL)
	animation_speed.add_item("Fast", GameSettings.AnimationSpeed.FAST)


func _connect_controls() -> void:
	music_player.finished.connect(music_player.play)
	back_button.pressed.connect(_on_back_pressed)
	master_slider.value_changed.connect(_on_audio_changed)
	music_slider.value_changed.connect(_on_audio_changed)
	sound_effects_slider.value_changed.connect(_on_audio_changed)
	display_mode.item_selected.connect(_on_display_mode_selected)
	apply_display_button.pressed.connect(_on_apply_display_pressed)
	display_confirmation.confirmed.connect(_on_display_confirmed)
	display_confirmation.get_cancel_button().pressed.connect(_on_display_canceled)
	display_confirmation.close_requested.connect(_on_display_canceled)
	display_countdown.timeout.connect(_on_display_countdown)
	text_size.item_selected.connect(_on_accessibility_changed)
	interface_scale.item_selected.connect(_on_accessibility_changed)
	reduced_motion.toggled.connect(_on_accessibility_changed)
	animation_speed.item_selected.connect(_on_accessibility_changed)
	tabs.tab_changed.connect(_on_tab_changed)
	reset_button.pressed.connect(reset_confirmation.popup_centered)
	reset_confirmation.confirmed.connect(_on_reset_confirmed)
	reset_progress_button.pressed.connect(progress_reset_confirmation.popup_centered)
	progress_reset_confirmation.confirmed.connect(_on_progress_reset_confirmed)


func _sync_controls_from_settings() -> void:
	_syncing_controls = true
	var current: GameSettings = SettingsManager.settings
	master_slider.value = current.master_volume
	music_slider.value = current.music_volume
	sound_effects_slider.value = current.sound_effects_volume
	_update_audio_value_labels()
	_select_item_by_id(display_mode, current.display_mode)
	_select_resolution(current.window_resolution)
	vsync.button_pressed = current.vsync_enabled
	_select_item_by_id(text_size, current.text_size)
	_select_item_by_id(interface_scale, current.interface_scale)
	reduced_motion.button_pressed = current.reduced_motion
	_select_item_by_id(animation_speed, current.animation_speed)
	_update_resolution_availability()
	_update_animation_speed_availability()
	_syncing_controls = false


func _on_audio_changed(_value: float) -> void:
	_update_audio_value_labels()
	if _syncing_controls:
		return
	SettingsManager.set_audio_volumes(
		master_slider.value,
		music_slider.value,
		sound_effects_slider.value
	)


func _update_audio_value_labels() -> void:
	master_value.text = str(roundi(master_slider.value)) + "%"
	music_value.text = str(roundi(music_slider.value)) + "%"
	sound_effects_value.text = str(roundi(sound_effects_slider.value)) + "%"


func _on_display_mode_selected(_index: int) -> void:
	_update_resolution_availability()


func _update_resolution_availability() -> void:
	resolution.disabled = (
		display_mode.get_selected_id() != GameSettings.DisplayMode.WINDOWED
	)


func _on_apply_display_pressed() -> void:
	_previous_display_settings = SettingsManager.settings.duplicate_settings()
	SettingsManager.preview_display(
		display_mode.get_selected_id(),
		RESOLUTIONS[resolution.selected],
		vsync.button_pressed
	)
	_display_seconds_remaining = DISPLAY_CONFIRMATION_SECONDS
	_update_display_confirmation_text()
	display_countdown.start()
	display_confirmation.popup_centered()


func _on_display_confirmed() -> void:
	display_countdown.stop()
	SettingsManager.confirm_display()
	_previous_display_settings = null
	apply_display_button.grab_focus()


func _on_display_canceled() -> void:
	_revert_display_preview()


func _on_display_countdown() -> void:
	_display_seconds_remaining -= 1
	if _display_seconds_remaining <= 0:
		display_confirmation.hide()
		_revert_display_preview()
		return
	_update_display_confirmation_text()


func _update_display_confirmation_text() -> void:
	display_confirmation.dialog_text = (
		"Keep these display settings?\n\nReverting in "
		+ str(_display_seconds_remaining)
		+ " seconds."
	)


func _revert_display_preview() -> void:
	display_countdown.stop()
	if _previous_display_settings == null:
		return
	SettingsManager.restore_display(_previous_display_settings)
	_previous_display_settings = null
	_sync_controls_from_settings()
	apply_display_button.grab_focus()


func _on_accessibility_changed(_value = null) -> void:
	_update_animation_speed_availability()
	if _syncing_controls:
		return
	SettingsManager.set_accessibility(
		text_size.get_selected_id(),
		interface_scale.get_selected_id(),
		reduced_motion.button_pressed,
		animation_speed.get_selected_id()
	)


func _update_animation_speed_availability() -> void:
	animation_speed.disabled = reduced_motion.button_pressed


func _on_tab_changed(tab_index: int) -> void:
	match tab_index:
		0:
			master_slider.grab_focus()
		1:
			display_mode.grab_focus()
		2:
			text_size.grab_focus()


func _on_reset_confirmed() -> void:
	SettingsManager.reset_to_defaults()
	_sync_controls_from_settings()
	master_slider.grab_focus()


func _on_progress_reset_confirmed() -> void:
	if ProgressionManager.reset_all_progress():
		HeroLoader.clear_selection()
		RelicManager.clear_selection()
	reset_progress_button.grab_focus()


func _on_back_pressed() -> void:
	if _navigation_in_progress:
		return
	_navigation_in_progress = true
	_set_controls_enabled(false)
	fade_rect.show()
	SettingsManager.play_animation(fade_player, "fade-out")
	await fade_player.animation_finished
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func _set_controls_enabled(enabled: bool) -> void:
	back_button.disabled = !enabled
	reset_button.disabled = !enabled
	reset_progress_button.disabled = !enabled
	tabs.mouse_filter = Control.MOUSE_FILTER_STOP if enabled else Control.MOUSE_FILTER_IGNORE


func _select_item_by_id(option: OptionButton, item_id: int) -> void:
	for index in range(option.item_count):
		if option.get_item_id(index) == item_id:
			option.select(index)
			return


func _select_resolution(window_resolution: Vector2i) -> void:
	var index := RESOLUTIONS.find(window_resolution)
	if index < 0:
		index = RESOLUTIONS.find(GameSettings.DEFAULT_RESOLUTION)
	resolution.select(maxi(index, 0))
