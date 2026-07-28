class_name JourneyClock
extends RefCounted

const DAYS_PER_WEEK := 7
const DAYS_PER_MONTH := 30
const DAYS_PER_YEAR := 360

var _elapsed_days := 0
var _flag_dates: Dictionary = {}


func get_elapsed_days() -> int:
	return _elapsed_days


func advance(time_days: int, added_flags: Array) -> void:
	_elapsed_days += maxi(time_days, 0)
	for flag in added_flags:
		_flag_dates[str(flag)] = _elapsed_days


func format_elapsed() -> String:
	if _elapsed_days == 0:
		return "Journey begins today"
	return format_duration(_elapsed_days) + " on the road"


static func format_choice_duration(time_days: int) -> String:
	return "Takes " + format_duration(time_days)


func resolve_card_text(card: Dictionary) -> Dictionary:
	var resolved := card.duplicate(true)
	var origin_flag := str(resolved.get("_callback_flag", ""))
	if origin_flag.is_empty():
		origin_flag = _find_latest_origin_flag(resolved.get("_callback_flags", []))
	_resolve_dictionary_strings(resolved, origin_flag)
	return resolved


func _find_latest_origin_flag(candidate_flags: Array) -> String:
	var latest_flag := ""
	var latest_day := -1
	for candidate in candidate_flags:
		var flag := str(candidate)
		if !_flag_dates.has(flag):
			continue
		var flag_day := int(_flag_dates[flag])
		if flag_day > latest_day:
			latest_day = flag_day
			latest_flag = flag
	return latest_flag


static func format_duration(total_days: int) -> String:
	var days := maxi(total_days, 0)
	if days == 0:
		return "less than a day"

	var parts: Array[String] = []
	var years := int(days / DAYS_PER_YEAR)
	days %= DAYS_PER_YEAR
	var months := int(days / DAYS_PER_MONTH)
	days %= DAYS_PER_MONTH
	var weeks := int(days / DAYS_PER_WEEK)
	days %= DAYS_PER_WEEK

	_append_unit(parts, years, "year")
	_append_unit(parts, months, "month")
	_append_unit(parts, weeks, "week")
	_append_unit(parts, days, "day")
	return _join_duration_parts(parts)


func _resolve_dictionary_strings(values: Dictionary, origin_flag: String) -> void:
	for key in values.keys():
		var value = values[key]
		if typeof(value) == TYPE_STRING:
			values[key] = _resolve_text(str(value), origin_flag)
		elif typeof(value) == TYPE_DICTIONARY:
			_resolve_dictionary_strings(value, origin_flag)
		elif typeof(value) == TYPE_ARRAY:
			_resolve_array_strings(value, origin_flag)


func _resolve_array_strings(values: Array, origin_flag: String) -> void:
	for index in range(values.size()):
		var value = values[index]
		if typeof(value) == TYPE_STRING:
			values[index] = _resolve_text(str(value), origin_flag)
		elif typeof(value) == TYPE_DICTIONARY:
			_resolve_dictionary_strings(value, origin_flag)
		elif typeof(value) == TYPE_ARRAY:
			_resolve_array_strings(value, origin_flag)


func _resolve_text(text: String, origin_flag: String) -> String:
	var time_since_origin := _elapsed_days
	if !origin_flag.is_empty() && _flag_dates.has(origin_flag):
		time_since_origin -= int(_flag_dates[origin_flag])
	return text.replace(
		"{time_since_origin}",
		_format_passage(time_since_origin)
	).replace(
		"{journey_duration}",
		format_duration(_elapsed_days)
	)


func _format_passage(days: int) -> String:
	if days <= 0:
		return "later that day"
	if days == 1:
		return "the following day"
	if days == 14:
		return "a fortnight later"
	return format_duration(days) + " later"


static func _append_unit(parts: Array[String], amount: int, unit: String) -> void:
	if amount <= 0:
		return
	parts.append(str(amount) + " " + unit + ("" if amount == 1 else "s"))


static func _join_duration_parts(parts: Array[String]) -> String:
	if parts.size() == 1:
		return parts[0]
	if parts.size() == 2:
		return parts[0] + " and " + parts[1]
	return ", ".join(parts.slice(0, parts.size() - 1)) + ", and " + parts[-1]
