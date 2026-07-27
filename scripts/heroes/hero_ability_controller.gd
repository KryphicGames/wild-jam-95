class_name HeroAbilityController
extends RefCounted

const STAT_NAMES := ["gold", "greed", "popularity"]

var _hero_id := ""


func initialize(hero_id: String) -> void:
	_hero_id = hero_id


func preview_choice(card: Dictionary, option: Dictionary) -> Dictionary:
	var effects: Dictionary = option.get("effects", {}).duplicate(true)
	var notes: Array[ModifierNote] = []
	match _hero_id:
		"knight":
			if int(effects.get("popularity", 0)) > 0:
				effects["popularity"] = int(effects.popularity) + 5
				notes.append(ModifierNote.positive("Knight's Honor adds 5 Popularity"))
		"merchant":
			if int(effects.get("gold", 0)) > 0:
				var bonus := ceili(float(effects.gold) * 0.25)
				effects["gold"] = int(effects.gold) + bonus
				effects["greed"] = int(effects.get("greed", 0)) + 3
				notes.append(ModifierNote.positive(
					"Merchant's Instinct adds " + str(bonus) + " Gold"
				))
				notes.append(ModifierNote.negative("Merchant's Instinct adds 3 Greed"))
		"scholar":
			if int(effects.get("greed", 0)) > 0:
				var reduction := mini(5, int(effects.greed))
				effects["greed"] = int(effects.greed) - reduction
				notes.append(ModifierNote.positive(
					"Measured Mind prevents " + str(reduction) + " Greed"
				))
		"outcast":
			if int(effects.get("popularity", 0)) < 0:
				effects["gold"] = int(effects.get("gold", 0)) + 10
				notes.append(ModifierNote.positive("Living Outside the Law adds 10 Gold"))
			elif int(effects.get("popularity", 0)) > 0:
				effects["popularity"] = maxi(0, int(effects.popularity) - 5)
				notes.append(ModifierNote.negative(
					"Distrusted reduces the Popularity gain by 5"
				))
		"healer":
			if int(effects.get("popularity", 0)) > 0 && int(effects.get("gold", 0)) < 0:
				var relief := mini(10, abs(int(effects.gold)))
				effects["gold"] = int(effects.gold) + relief
				notes.append(ModifierNote.positive(
					"Caregiver reduces the Gold cost by " + str(relief)
				))
			elif int(effects.get("gold", 0)) > 0:
				effects["gold"] = floori(float(effects.gold) * 0.75)
				notes.append(ModifierNote.negative("Selfless Calling reduces the Gold gain"))
		"witch":
			if int(effects.get("greed", 0)) > 0:
				effects["gold"] = int(effects.get("gold", 0)) + 15
				notes.append(ModifierNote.positive("Forbidden Practice adds 15 Gold"))
			if int(effects.get("popularity", 0)) > 0:
				effects["popularity"] = maxi(0, int(effects.popularity) - 5)
				notes.append(ModifierNote.negative(
					"Feared Name reduces the Popularity gain by 5"
				))
		"noble":
			var popularity := int(effects.get("popularity", 0))
			if popularity > 0:
				effects["popularity"] = popularity + ceili(float(popularity) * 0.5)
				notes.append(ModifierNote.positive(
					"Noble Bearing increases the Popularity gain"
				))
			elif popularity < 0:
				effects["popularity"] = popularity * 2
				notes.append(ModifierNote.negative(
					"Public Obligation doubles the Popularity loss"
				))
		"hunter":
			if card.get("tags", []).has("wilderness"):
				effects["gold"] = int(effects.get("gold", 0)) + 5
				effects["popularity"] = int(effects.get("popularity", 0)) + 5
				notes.append(ModifierNote.positive(
					"Trailcraft adds 5 Gold and 5 Popularity"
				))
			elif card.get("tags", []).has("courtly"):
				effects["greed"] = int(effects.get("greed", 0)) + 5
				notes.append(ModifierNote.negative(
					"Uncomfortable at Court adds 5 Greed"
				))
		"gambler":
			var magnifies_benefit := false
			var magnifies_cost := false
			for stat_name in STAT_NAMES:
				var change := int(effects.get(stat_name, 0))
				if change != 0:
					effects[stat_name] = roundi(float(change) * 1.5)
					var is_benefit: bool = (
						(stat_name == "greed" && change < 0)
						|| (stat_name != "greed" && change > 0)
					)
					magnifies_benefit = magnifies_benefit || is_benefit
					magnifies_cost = magnifies_cost || !is_benefit
			if magnifies_benefit:
				notes.append(ModifierNote.positive("All In increases favorable changes by half"))
			if magnifies_cost:
				notes.append(ModifierNote.negative("All In increases harmful changes by half"))
		"orphan":
			if bool(card.get("_is_callback", false)):
				effects["gold"] = int(effects.get("gold", 0)) + 10
				effects["popularity"] = int(effects.get("popularity", 0)) + 5
				notes.append(ModifierNote.positive(
					"Remembered Faces add 10 Gold and 5 Popularity"
				))
		"dragon_keeper":
			if card.get("tags", []).has("dragon"):
				effects["greed"] = int(effects.get("greed", 0)) - 5
				effects["popularity"] = int(effects.get("popularity", 0)) + 5
				notes.append(ModifierNote.positive(
					"Draconic Bond reduces Greed and adds Popularity"
				))
			elif int(effects.get("gold", 0)) < 0:
				effects["gold"] = int(effects.gold) - 5
				notes.append(ModifierNote.negative(
					"Costly Companion adds 5 to the Gold cost"
				))
	return {"effects": effects, "notes": notes}
