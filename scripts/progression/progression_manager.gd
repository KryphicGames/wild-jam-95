extends Node

signal relic_unlocked(relic_id: String)
signal hero_unlocked(hero_id: String)
signal progression_reset

const RELICS_SECTION := "relics"
const ENDINGS_SECTION := "endings"
const HEROES_SECTION := "heroes"
const DEFAULT_HERO_IDS := ["knight", "merchant", "scholar"]

var _store := ProgressionStore.new()
var _progression := ConfigFile.new()


func _ready() -> void:
	_progression = _store.load_progression()


func unlock_relic(relic_id: String) -> bool:
	if relic_id.is_empty() || is_relic_unlocked(relic_id):
		return false
	_progression.set_value(RELICS_SECTION, relic_id, true)
	if !_store.save_progression(_progression):
		_progression.erase_section_key(RELICS_SECTION, relic_id)
		return false
	relic_unlocked.emit(relic_id)
	return true


func is_relic_unlocked(relic_id: String) -> bool:
	return bool(_progression.get_value(RELICS_SECTION, relic_id, false))


func get_unlocked_relic_ids() -> Array[String]:
	return _get_enabled_ids(RELICS_SECTION)


func unlock_hero(hero_id: String) -> bool:
	if hero_id.is_empty() || is_hero_unlocked(hero_id):
		return false
	_progression.set_value(HEROES_SECTION, hero_id, true)
	if !_store.save_progression(_progression):
		_progression.erase_section_key(HEROES_SECTION, hero_id)
		return false
	hero_unlocked.emit(hero_id)
	return true


func is_hero_unlocked(hero_id: String) -> bool:
	return DEFAULT_HERO_IDS.has(hero_id) || bool(
		_progression.get_value(HEROES_SECTION, hero_id, false)
	)


func get_unlocked_hero_ids() -> Array[String]:
	var unlocked_ids: Array[String] = []
	for hero_id in DEFAULT_HERO_IDS:
		unlocked_ids.append(hero_id)
	for hero_id in _get_enabled_ids(HEROES_SECTION):
		if !unlocked_ids.has(hero_id):
			unlocked_ids.append(hero_id)
	unlocked_ids.sort()
	return unlocked_ids


func record_ending(ending_id: String) -> void:
	if ending_id.is_empty() || ending_id == "unwritten_legend":
		return
	_progression.set_value(ENDINGS_SECTION, ending_id, true)
	_store.save_progression(_progression)


func is_ending_discovered(ending_id: String) -> bool:
	return bool(_progression.get_value(ENDINGS_SECTION, ending_id, false))


func get_discovered_ending_ids() -> Array[String]:
	return _get_enabled_ids(ENDINGS_SECTION)


func reset_all_progress() -> bool:
	if !_store.reset_progression():
		return false
	_progression = ConfigFile.new()
	progression_reset.emit()
	return true


func _get_enabled_ids(section: String) -> Array[String]:
	var enabled_ids: Array[String] = []
	for entry_id in _progression.get_section_keys(section):
		if bool(_progression.get_value(section, entry_id, false)):
			enabled_ids.append(str(entry_id))
	enabled_ids.sort()
	return enabled_ids
