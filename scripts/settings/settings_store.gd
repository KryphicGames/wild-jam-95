class_name SettingsStore
extends RefCounted

const SAVE_PATH := "user://settings.cfg"
const AUDIO_SECTION := "audio"
const DISPLAY_SECTION := "display"
const ACCESSIBILITY_SECTION := "accessibility"


func load_settings() -> GameSettings:
	var settings := GameSettings.new()
	var config := ConfigFile.new()
	var load_error := config.load(SAVE_PATH)
	if load_error == ERR_FILE_NOT_FOUND:
		return settings
	if load_error != OK:
		Log.Warn(
			"The settings file could not be read. Defaults will be used. Error: "
			+ str(load_error),
			"SettingsStore"
		)
		return settings

	settings.master_volume = _read_percentage(
		config,
		AUDIO_SECTION,
		"master_volume",
		settings.master_volume
	)
	settings.music_volume = _read_percentage(
		config,
		AUDIO_SECTION,
		"music_volume",
		settings.music_volume
	)
	settings.sound_effects_volume = _read_percentage(
		config,
		AUDIO_SECTION,
		"sound_effects_volume",
		settings.sound_effects_volume
	)
	settings.display_mode = clampi(
		int(config.get_value(DISPLAY_SECTION, "mode", settings.display_mode)),
		GameSettings.DisplayMode.WINDOWED,
		GameSettings.DisplayMode.EXCLUSIVE_FULLSCREEN
	) as GameSettings.DisplayMode
	settings.window_resolution = Vector2i(
		maxi(640, int(config.get_value(
			DISPLAY_SECTION,
			"window_width",
			settings.window_resolution.x
		))),
		maxi(360, int(config.get_value(
			DISPLAY_SECTION,
			"window_height",
			settings.window_resolution.y
		)))
	)
	settings.vsync_enabled = bool(config.get_value(
		DISPLAY_SECTION,
		"vsync_enabled",
		settings.vsync_enabled
	))
	settings.text_size = clampi(
		int(config.get_value(ACCESSIBILITY_SECTION, "text_size", settings.text_size)),
		GameSettings.TextSize.NORMAL,
		GameSettings.TextSize.EXTRA_LARGE
	) as GameSettings.TextSize
	settings.interface_scale = clampi(
		int(config.get_value(
			ACCESSIBILITY_SECTION,
			"interface_scale",
			settings.interface_scale
		)),
		GameSettings.InterfaceScale.COMPACT,
		GameSettings.InterfaceScale.LARGE
	) as GameSettings.InterfaceScale
	settings.reduced_motion = bool(config.get_value(
		ACCESSIBILITY_SECTION,
		"reduced_motion",
		settings.reduced_motion
	))
	settings.animation_speed = clampi(
		int(config.get_value(
			ACCESSIBILITY_SECTION,
			"animation_speed",
			settings.animation_speed
		)),
		GameSettings.AnimationSpeed.NORMAL,
		GameSettings.AnimationSpeed.FAST
	) as GameSettings.AnimationSpeed
	return settings


func save_settings(settings: GameSettings) -> bool:
	var config := ConfigFile.new()
	config.set_value(AUDIO_SECTION, "master_volume", settings.master_volume)
	config.set_value(AUDIO_SECTION, "music_volume", settings.music_volume)
	config.set_value(
		AUDIO_SECTION,
		"sound_effects_volume",
		settings.sound_effects_volume
	)
	config.set_value(DISPLAY_SECTION, "mode", settings.display_mode)
	config.set_value(
		DISPLAY_SECTION,
		"window_width",
		settings.window_resolution.x
	)
	config.set_value(
		DISPLAY_SECTION,
		"window_height",
		settings.window_resolution.y
	)
	config.set_value(DISPLAY_SECTION, "vsync_enabled", settings.vsync_enabled)
	config.set_value(ACCESSIBILITY_SECTION, "text_size", settings.text_size)
	config.set_value(
		ACCESSIBILITY_SECTION,
		"interface_scale",
		settings.interface_scale
	)
	config.set_value(
		ACCESSIBILITY_SECTION,
		"reduced_motion",
		settings.reduced_motion
	)
	config.set_value(
		ACCESSIBILITY_SECTION,
		"animation_speed",
		settings.animation_speed
	)

	var save_error := config.save(SAVE_PATH)
	if save_error == OK:
		return true
	Log.Error(
		"The settings file could not be saved. Error: " + str(save_error),
		"SettingsStore"
	)
	return false


func _read_percentage(
	config: ConfigFile,
	section: String,
	key: String,
	default_value: float
) -> float:
	return clampf(float(config.get_value(section, key, default_value)), 0.0, 100.0)
