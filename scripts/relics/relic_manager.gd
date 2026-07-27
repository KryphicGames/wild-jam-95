extends Node

const MAX_STARTING_RELICS := 3

const DEFINITIONS := {
	"shrine_candle": {
		"title": "Shrine Candle",
		"description": "The first choice that costs Gold each run costs 10 less.",
		"unlock_hint": "Claim what waits beneath the ancient shrine."
	},
	"wolf_token": {
		"title": "Wolf's Token",
		"description": "The first choice that would cost Popularity each run loses none.",
		"unlock_hint": "Show lasting mercy to a creature of the wild."
	},
	"travelers_ribbon": {
		"title": "Traveler's Ribbon",
		"description": "Choices that increase Popularity also reduce Greed by 5.",
		"unlock_hint": "Give a child more than a handful of coins."
	},
	"merchants_ledger": {
		"title": "Merchant's Ledger",
		"description": "Gold gains are increased by half, but each such gain adds 5 Greed.",
		"unlock_hint": "Settle an old account in your favor."
	},
	"ashen_coin": {
		"title": "Ashen Coin",
		"description": "Choices that cost Popularity also grant 10 Gold.",
		"unlock_hint": "Follow an Outcast's map to the city beneath the road."
	},
	"healers_satchel": {
		"title": "Healer's Satchel",
		"description": "Helpful choices that cost Gold cost up to 5 less.",
		"unlock_hint": "Carry medicine through a village that has lost hope."
	},
	"blackthorn_charm": {
		"title": "Blackthorn Charm",
		"description": "Choices that increase Greed also grant 10 Gold.",
		"unlock_hint": "Answer the three voices waiting in the blackthorn grove."
	},
	"royal_signet": {
		"title": "Royal Signet",
		"description": "Every positive Popularity change gains 5 more.",
		"unlock_hint": "Decide who may carry the authority of a forgotten crown."
	},
	"hunters_compass": {
		"title": "Hunter's Compass",
		"description": "Wilderness choices grant 5 additional Gold.",
		"unlock_hint": "Track the beast that leaves no prints."
	},
	"loaded_die": {
		"title": "Loaded Die",
		"description": "Every Gold gain and cost is increased by one quarter.",
		"unlock_hint": "Win a wager against someone who has never lost."
	},
	"family_locket": {
		"title": "Family Locket",
		"description": "Callback events grant 5 additional Gold and Popularity.",
		"unlock_hint": "Return a locket to the family it has been seeking."
	},
	"dragon_scale": {
		"title": "Dragon Scale",
		"description": "The first choice that would increase Greed each run gains none.",
		"unlock_hint": "Earn a scale freely given by an elder dragon."
	}
}

var _selected_relic_ids: Array[String] = []


func get_definition(relic_id: String) -> Dictionary:
	if !DEFINITIONS.has(relic_id):
		return {}
	return DEFINITIONS[relic_id].duplicate(true)


func get_unlocked_definitions() -> Array[Dictionary]:
	var definitions: Array[Dictionary] = []
	for relic_id in ProgressionManager.get_unlocked_relic_ids():
		var definition := get_definition(relic_id)
		if definition.is_empty():
			continue
		definition["id"] = relic_id
		definitions.append(definition)
	definitions.sort_custom(func(left: Dictionary, right: Dictionary):
		return str(left.title) < str(right.title)
	)
	return definitions


func select_starting_relics(relic_ids: Array[String]) -> bool:
	if relic_ids.size() > MAX_STARTING_RELICS:
		return false
	var unique_ids: Array[String] = []
	for relic_id in relic_ids:
		if unique_ids.has(relic_id):
			continue
		if !DEFINITIONS.has(relic_id) || !ProgressionManager.is_relic_unlocked(relic_id):
			return false
		unique_ids.append(relic_id)
	_selected_relic_ids = unique_ids
	return true


func get_selected_relic_ids() -> Array[String]:
	return _selected_relic_ids.duplicate()


func clear_selection() -> void:
	_selected_relic_ids.clear()
