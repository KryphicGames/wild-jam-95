class_name GameSettings
extends RefCounted

enum DisplayMode {
	WINDOWED,
	BORDERLESS_FULLSCREEN,
	EXCLUSIVE_FULLSCREEN
}

enum TextSize {
	NORMAL,
	LARGE,
	EXTRA_LARGE
}

enum InterfaceScale {
	COMPACT,
	STANDARD,
	LARGE
}

enum AnimationSpeed {
	NORMAL,
	FAST
}

const DEFAULT_RESOLUTION := Vector2i(1280, 720)

var master_volume := 100.0
var music_volume := 80.0
var sound_effects_volume := 90.0
var display_mode := DisplayMode.BORDERLESS_FULLSCREEN
var window_resolution := DEFAULT_RESOLUTION
var vsync_enabled := true
var text_size := TextSize.NORMAL
var interface_scale := InterfaceScale.STANDARD
var reduced_motion := false
var animation_speed := AnimationSpeed.NORMAL


func reset_to_defaults() -> void:
	master_volume = 100.0
	music_volume = 80.0
	sound_effects_volume = 90.0
	display_mode = DisplayMode.BORDERLESS_FULLSCREEN
	window_resolution = DEFAULT_RESOLUTION
	vsync_enabled = true
	text_size = TextSize.NORMAL
	interface_scale = InterfaceScale.STANDARD
	reduced_motion = false
	animation_speed = AnimationSpeed.NORMAL


func copy_from(other: GameSettings) -> void:
	master_volume = other.master_volume
	music_volume = other.music_volume
	sound_effects_volume = other.sound_effects_volume
	display_mode = other.display_mode
	window_resolution = other.window_resolution
	vsync_enabled = other.vsync_enabled
	text_size = other.text_size
	interface_scale = other.interface_scale
	reduced_motion = other.reduced_motion
	animation_speed = other.animation_speed


func duplicate_settings() -> GameSettings:
	var copy := GameSettings.new()
	copy.copy_from(self)
	return copy
