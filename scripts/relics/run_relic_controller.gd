class_name RunRelicController
extends RefCounted

const SHRINE_CANDLE := "shrine_candle"
const WOLF_TOKEN := "wolf_token"
const TRAVELERS_RIBBON := "travelers_ribbon"
const MERCHANTS_LEDGER := "merchants_ledger"
const ASHEN_COIN := "ashen_coin"
const HEALERS_SATCHEL := "healers_satchel"
const BLACKTHORN_CHARM := "blackthorn_charm"
const ROYAL_SIGNET := "royal_signet"
const HUNTERS_COMPASS := "hunters_compass"
const LOADED_DIE := "loaded_die"
const FAMILY_LOCKET := "family_locket"
const DRAGON_SCALE := "dragon_scale"

var _active_relic_ids: Array[String] = []
var _pending_relic_id := ""
var _shrine_candle_used := false
var _wolf_token_used := false
var _dragon_scale_used := false


func initialize(starting_relic_ids: Array[String]) -> void:
	_active_relic_ids.clear()
	for relic_id in starting_relic_ids:
		if _active_relic_ids.size() >= RelicManager.MAX_EQUIPPED_RELICS:
			break
		if !_active_relic_ids.has(relic_id):
			_active_relic_ids.append(relic_id)
	_pending_relic_id = ""
	_shrine_candle_used = false
	_wolf_token_used = false
	_dragon_scale_used = false


func preview_choice(
	card: Dictionary,
	option: Dictionary,
	base_effects: Dictionary = {}
) -> Dictionary:
	var authored_effects: Dictionary = option.get("effects", {})
	var effective_effects := (
		authored_effects.duplicate(true)
		if base_effects.is_empty()
		else base_effects.duplicate(true)
	)
	var notes: Array[ModifierNote] = []
	var spent_relics: Array[String] = []

	if _has_active_relic(SHRINE_CANDLE) && !_shrine_candle_used:
		var gold_change := int(effective_effects.get("gold", 0))
		if gold_change < 0:
			var discount := mini(10, abs(gold_change))
			effective_effects["gold"] = gold_change + discount
			notes.append(ModifierNote.positive(
				"Shrine Candle saves " + str(discount) + " Gold"
			))
			spent_relics.append(SHRINE_CANDLE)

	if _has_active_relic(WOLF_TOKEN) && !_wolf_token_used:
		var popularity_change := int(effective_effects.get("popularity", 0))
		if popularity_change < 0:
			effective_effects["popularity"] = 0
			notes.append(ModifierNote.positive(
				"Wolf's Token prevents the Popularity loss"
			))
			spent_relics.append(WOLF_TOKEN)

	if _has_active_relic(TRAVELERS_RIBBON):
		if int(effective_effects.get("popularity", 0)) > 0:
			effective_effects["greed"] = int(effective_effects.get("greed", 0)) - 5
			notes.append(ModifierNote.positive("Traveler's Ribbon reduces Greed by 5"))

	if _has_active_relic(MERCHANTS_LEDGER):
		var gold_gain := int(effective_effects.get("gold", 0))
		if gold_gain > 0:
			var bonus_gold := ceili(float(gold_gain) * 0.5)
			effective_effects["gold"] = gold_gain + bonus_gold
			effective_effects["greed"] = int(effective_effects.get("greed", 0)) + 5
			notes.append(ModifierNote.positive(
				"Merchant's Ledger adds " + str(bonus_gold) + " Gold"
			))
			notes.append(ModifierNote.negative("Merchant's Ledger adds 5 Greed"))

	if _has_active_relic(ASHEN_COIN) && int(effective_effects.get("popularity", 0)) < 0:
		effective_effects["gold"] = int(effective_effects.get("gold", 0)) + 10
		notes.append(ModifierNote.positive("Ashen Coin adds 10 Gold"))

	if (
		_has_active_relic(HEALERS_SATCHEL)
		&& int(effective_effects.get("popularity", 0)) > 0
		&& int(effective_effects.get("gold", 0)) < 0
	):
		var satchel_relief := mini(5, abs(int(effective_effects.gold)))
		effective_effects["gold"] = int(effective_effects.gold) + satchel_relief
		notes.append(ModifierNote.positive(
			"Healer's Satchel saves " + str(satchel_relief) + " Gold"
		))

	if _has_active_relic(BLACKTHORN_CHARM) && int(effective_effects.get("greed", 0)) > 0:
		effective_effects["gold"] = int(effective_effects.get("gold", 0)) + 10
		notes.append(ModifierNote.positive("Blackthorn Charm adds 10 Gold"))

	if _has_active_relic(ROYAL_SIGNET) && int(effective_effects.get("popularity", 0)) > 0:
		effective_effects["popularity"] = int(effective_effects.popularity) + 5
		notes.append(ModifierNote.positive("Royal Signet adds 5 Popularity"))

	if _has_active_relic(HUNTERS_COMPASS) && card.get("tags", []).has("wilderness"):
		effective_effects["gold"] = int(effective_effects.get("gold", 0)) + 5
		notes.append(ModifierNote.positive("Hunter's Compass adds 5 Gold"))

	if _has_active_relic(LOADED_DIE):
		var die_gold := int(effective_effects.get("gold", 0))
		if die_gold != 0:
			effective_effects["gold"] = roundi(float(die_gold) * 1.25)
			if die_gold > 0:
				notes.append(ModifierNote.positive(
					"Loaded Die increases the Gold gain by one quarter"
				))
			else:
				notes.append(ModifierNote.negative(
					"Loaded Die increases the Gold cost by one quarter"
				))

	if _has_active_relic(FAMILY_LOCKET) && bool(card.get("_is_callback", false)):
		effective_effects["gold"] = int(effective_effects.get("gold", 0)) + 5
		effective_effects["popularity"] = int(effective_effects.get("popularity", 0)) + 5
		notes.append(ModifierNote.positive(
			"Family Locket adds 5 Gold and 5 Popularity"
		))

	if (
		_has_active_relic(DRAGON_SCALE)
		&& !_dragon_scale_used
		&& int(effective_effects.get("greed", 0)) > 0
	):
		effective_effects["greed"] = 0
		notes.append(ModifierNote.positive("Dragon Scale prevents the Greed gain"))
		spent_relics.append(DRAGON_SCALE)

	return {
		"effects": effective_effects,
		"notes": notes,
		"spent_relics": spent_relics
	}


func commit_choice(preview: Dictionary) -> void:
	var spent_relics: Array = preview.get("spent_relics", [])
	_shrine_candle_used = _shrine_candle_used || spent_relics.has(SHRINE_CANDLE)
	_wolf_token_used = _wolf_token_used || spent_relics.has(WOLF_TOKEN)
	_dragon_scale_used = _dragon_scale_used || spent_relics.has(DRAGON_SCALE)


func discover_from_effects(effects: Dictionary) -> Dictionary:
	var relic_id := str(effects.get("unlock_relic", ""))
	if relic_id.is_empty() || !ProgressionManager.unlock_relic(relic_id):
		return {}
	var became_active := false
	var requires_swap := false
	if (
		!_active_relic_ids.has(relic_id)
		&& _active_relic_ids.size() < RelicManager.MAX_EQUIPPED_RELICS
	):
		_active_relic_ids.append(relic_id)
		became_active = true
	elif !_active_relic_ids.has(relic_id):
		_pending_relic_id = relic_id
		requires_swap = true
	return {
		"id": relic_id,
		"definition": RelicManager.get_definition(relic_id),
		"became_active": became_active,
		"requires_swap": requires_swap
	}


func resolve_pending_relic(replaced_relic_id: String) -> bool:
	if _pending_relic_id.is_empty():
		return false
	if replaced_relic_id.is_empty():
		_pending_relic_id = ""
		return true
	var replaced_index := _active_relic_ids.find(replaced_relic_id)
	if replaced_index < 0:
		return false
	_active_relic_ids[replaced_index] = _pending_relic_id
	_pending_relic_id = ""
	return true


func get_active_relics() -> Array[Dictionary]:
	var active_relics: Array[Dictionary] = []
	for relic_id in _active_relic_ids:
		_append_relic(active_relics, relic_id)
	return active_relics


func _has_active_relic(relic_id: String) -> bool:
	return _active_relic_ids.has(relic_id)


func _append_relic(relics: Array[Dictionary], relic_id: String) -> void:
	var definition := RelicManager.get_definition(relic_id)
	if definition.is_empty():
		return
	definition["id"] = relic_id
	definition["is_spent"] = (
		(relic_id == SHRINE_CANDLE && _shrine_candle_used)
		|| (relic_id == WOLF_TOKEN && _wolf_token_used)
		|| (relic_id == DRAGON_SCALE && _dragon_scale_used)
	)
	relics.append(definition)
