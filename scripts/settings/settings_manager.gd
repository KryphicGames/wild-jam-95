extends Node

signal settings_changed

const MASTER_BUS := &"Master"
const MUSIC_BUS := &"Music"
const SOUND_EFFECTS_BUS := &"SFX"
const FAST_ANIMATION_MULTIPLIER := 1.75
const REDUCED_MOTION_MULTIPLIER := 100.0
const FONT_SIZE_KEYS := [
	&"font_size",
	&"normal_font_size",
	&"bold_font_size",
	&"bold_italics_font_size",
	&"italics_font_size",
	&"mono_font_size"
]

var settings: GameSettings
var _store := SettingsStore.new()
var _base_fallback_font_size := 16


func _ready() -> void:
	_base_fallback_font_size = ThemeDB.fallback_font_size
	_ensure_audio_bus(MUSIC_BUS)
	_ensure_audio_bus(SOUND_EFFECTS_BUS)
	settings = _store.load_settings()
	apply_all()
	get_tree().node_added.connect(_on_node_added)


func set_audio_volumes(master: float, music: float, sound_effects: float) -> void:
	settings.master_volume = clampf(master, 0.0, 100.0)
	settings.music_volume = clampf(music, 0.0, 100.0)
	settings.sound_effects_volume = clampf(sound_effects, 0.0, 100.0)
	_apply_audio()
	_save_and_notify()


func preview_display(mode: int, resolution: Vector2i, vsync_enabled: bool) -> void:
	settings.display_mode = mode as GameSettings.DisplayMode
	settings.window_resolution = resolution
	settings.vsync_enabled = vsync_enabled
	_apply_display()
	settings_changed.emit()


func confirm_display() -> void:
	_save_and_notify()


func restore_display(previous_settings: GameSettings) -> void:
	settings.display_mode = previous_settings.display_mode
	settings.window_resolution = previous_settings.window_resolution
	settings.vsync_enabled = previous_settings.vsync_enabled
	_apply_display()
	settings_changed.emit()


func set_accessibility(
	text_size: int,
	interface_scale: int,
	reduced_motion: bool,
	animation_speed: int
) -> void:
	settings.text_size = text_size as GameSettings.TextSize
	settings.interface_scale = interface_scale as GameSettings.InterfaceScale
	settings.reduced_motion = reduced_motion
	settings.animation_speed = animation_speed as GameSettings.AnimationSpeed
	_apply_interface_scale()
	_apply_text_scale_to_tree()
	_save_and_notify()


func reset_to_defaults() -> void:
	settings.reset_to_defaults()
	apply_all()
	_save_and_notify()


func apply_all() -> void:
	_apply_audio()
	_apply_display()
	_apply_interface_scale()
	_apply_text_scale_to_tree()


func get_motion_duration(base_duration: float) -> float:
	if settings == null || settings.reduced_motion:
		return 0.0
	return base_duration / get_animation_speed_multiplier()


func get_animation_speed_multiplier() -> float:
	if settings == null:
		return 1.0
	if settings.reduced_motion:
		return REDUCED_MOTION_MULTIPLIER
	if settings.animation_speed == GameSettings.AnimationSpeed.FAST:
		return FAST_ANIMATION_MULTIPLIER
	return 1.0


func get_readability_profile() -> ReadabilityProfile:
	match settings.text_size:
		GameSettings.TextSize.LARGE:
			return ReadabilityProfile.new(
				1.15, 820.0, 330.0, 380.0, 365.0,
				Vector2(290, 380), 350.0, 500.0, 290.0, 32, 10
			)
		GameSettings.TextSize.EXTRA_LARGE:
			return ReadabilityProfile.new(
				1.3, 880.0, 370.0, 385.0, 410.0,
				Vector2(310, 420), 380.0, 570.0, 310.0, 36, 12
			)
		_:
			return ReadabilityProfile.new(
				1.0, 760.0, 300.0, 350.0, 330.0,
				Vector2(270, 350), 320.0, 410.0, 270.0, 28, 8
			)


func play_animation(animation_player: AnimationPlayer, animation_name: StringName) -> void:
	animation_player.play(
		animation_name,
		-1.0,
		get_animation_speed_multiplier()
	)


func _apply_audio() -> void:
	_set_bus_volume(MASTER_BUS, settings.master_volume)
	_set_bus_volume(MUSIC_BUS, settings.music_volume)
	_set_bus_volume(SOUND_EFFECTS_BUS, settings.sound_effects_volume)


func _apply_display() -> void:
	# Godot's embedded-game and headless contexts can expose a window while
	# reporting no physical screens. Window-mode APIs are not valid there.
	if DisplayServer.get_screen_count() <= 0:
		return

	match settings.display_mode:
		GameSettings.DisplayMode.WINDOWED:
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_size(settings.window_resolution)
			_center_window()
		GameSettings.DisplayMode.EXCLUSIVE_FULLSCREEN:
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		_:
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

	if settings.vsync_enabled:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)


func _apply_interface_scale() -> void:
	if !is_inside_tree():
		return
	get_tree().root.content_scale_factor = _get_interface_scale()


func _center_window() -> void:
	var screen_count := DisplayServer.get_screen_count()
	if screen_count <= 0:
		return
	var screen := DisplayServer.window_get_current_screen()
	if screen < 0 || screen >= screen_count:
		screen = 0
	var usable_rect := DisplayServer.screen_get_usable_rect(screen)
	var window_size := DisplayServer.window_get_size()
	var remaining_space := usable_rect.size - window_size
	DisplayServer.window_set_position(
		usable_rect.position + Vector2i(Vector2(remaining_space) / 2.0)
	)


func _apply_text_scale_to_tree() -> void:
	if !is_inside_tree():
		return
	ThemeDB.fallback_font_size = roundi(
		float(_base_fallback_font_size) * _get_text_scale()
	)
	_apply_text_scale(get_tree().root)


func _apply_text_scale(node: Node) -> void:
	if node is Control:
		var control := node as Control
		for font_size_key in FONT_SIZE_KEYS:
			var metadata_key := "settings_base_" + str(font_size_key)
			if control.has_theme_font_size_override(font_size_key):
				if !control.has_meta(metadata_key):
					control.set_meta(
						metadata_key,
						control.get_theme_font_size(font_size_key)
					)
				control.add_theme_font_size_override(
					font_size_key,
					roundi(float(control.get_meta(metadata_key)) * _get_text_scale())
				)
	for child in node.get_children():
		_apply_text_scale(child)


func _get_text_scale() -> float:
	return get_readability_profile().text_scale


func _get_interface_scale() -> float:
	match settings.interface_scale:
		GameSettings.InterfaceScale.COMPACT:
			return 0.85
		GameSettings.InterfaceScale.LARGE:
			return 1.1
		_:
			return 1.0


func _ensure_audio_bus(bus_name: StringName) -> void:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	AudioServer.add_bus()
	var bus_index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(bus_index, bus_name)
	AudioServer.set_bus_send(bus_index, MASTER_BUS)


func _set_bus_volume(bus_name: StringName, percentage: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index < 0:
		return
	var normalized := clampf(percentage / 100.0, 0.0, 1.0)
	AudioServer.set_bus_mute(bus_index, is_zero_approx(normalized))
	AudioServer.set_bus_volume_db(
		bus_index,
		linear_to_db(maxf(normalized, 0.0001))
	)


func _on_node_added(node: Node) -> void:
	if node is Control:
		_apply_text_scale.call_deferred(node)


func _save_and_notify() -> void:
	_store.save_settings(settings)
	settings_changed.emit()
