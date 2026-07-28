class_name ProgressionStore
extends RefCounted

const SAVE_PATH := "user://progression.cfg"
const LEGACY_ENDINGS_PATH := "user://ending_collection.cfg"
const RELICS_SECTION := "relics"
const ENDINGS_SECTION := "endings"


func load_progression() -> ConfigFile:
	var progression := ConfigFile.new()
	var load_error := progression.load(SAVE_PATH)
	if load_error != OK && load_error != ERR_FILE_NOT_FOUND:
		Log.Warn(
			"Progression could not be read. Error: " + str(load_error),
			"ProgressionStore"
		)
	_import_legacy_endings(progression)
	return progression


func save_progression(progression: ConfigFile) -> bool:
	var save_error := progression.save(SAVE_PATH)
	if save_error == OK:
		return true
	Log.Error(
		"Progression could not be saved. Error: " + str(save_error),
		"ProgressionStore"
	)
	return false


func reset_progression() -> bool:
	var reset_succeeded := true
	for save_path in [SAVE_PATH, LEGACY_ENDINGS_PATH]:
		if !FileAccess.file_exists(save_path):
			continue
		var remove_error := DirAccess.remove_absolute(
			ProjectSettings.globalize_path(save_path)
		)
		if remove_error != OK:
			reset_succeeded = false
			Log.Error(
				"Progression file could not be removed. Error: " + str(remove_error),
				"ProgressionStore"
			)
	return reset_succeeded


func _import_legacy_endings(progression: ConfigFile) -> void:
	if !FileAccess.file_exists(LEGACY_ENDINGS_PATH):
		return
	var legacy := ConfigFile.new()
	if legacy.load(LEGACY_ENDINGS_PATH) != OK:
		return
	var imported_any := false
	for ending_id in legacy.get_section_keys(ENDINGS_SECTION):
		if !bool(legacy.get_value(ENDINGS_SECTION, ending_id, false)):
			continue
		if bool(progression.get_value(ENDINGS_SECTION, ending_id, false)):
			continue
		progression.set_value(ENDINGS_SECTION, ending_id, true)
		imported_any = true
	if imported_any:
		save_progression(progression)
