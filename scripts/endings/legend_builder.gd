class_name LegendBuilder
extends RefCounted

const LEGEND_TRAIT_CATALOG := preload("res://scripts/traits/legend_trait_catalog.gd")
const ENDING_HERO_REQUIREMENTS := {
	"outcast_king_below": "outcast",
	"outcast_free_roads": "outcast",
	"outcast_city_sealed": "outcast",
	"healer_miracle": "healer",
	"healer_hard_mercy": "healer",
	"healer_burned_plague": "healer",
	"witch_coven_reborn": "witch",
	"witch_moon_bound": "witch",
	"witch_night_broken": "witch",
	"noble_crown_restored": "noble",
	"noble_council_founded": "noble",
	"noble_crown_claimed": "noble",
	"hunter_wild_guardian": "hunter",
	"hunter_great_trophy": "hunter",
	"hunter_truce": "hunter",
	"gambler_fate_won": "gambler",
	"gambler_house_broken": "gambler",
	"gambler_walked_away": "gambler",
	"orphan_found_family": "orphan",
	"orphan_hidden_home": "orphan",
	"orphan_road_family": "orphan",
	"dragon_keeper_skybound": "dragon_keeper",
	"dragon_keeper_sanctuary": "dragon_keeper",
	"dragon_keeper_last_scale": "dragon_keeper"
}
const ENDINGS := {
	"dragon_defender": {
		"title": "Guardian of the Dragon",
		"epilogue": "You stood between the colossal dragon and the valley. In time, even those who once feared the creature spoke of the hero who taught power to show mercy."
	},
	"dragon_master": {
		"title": "Master of Dragons",
		"epilogue": "The dragon bowed, and the realm learned to fear the authority in your voice. Whether your command brought safety or merely a different danger became a question for future legends."
	},
	"dragon_thief": {
		"title": "Thief of the Dragon's Hoard",
		"epilogue": "You escaped beneath the dragon's fury carrying a fortune. The valley survived without your aid, and every glittering coin carried the memory of what you chose to leave behind."
	},
	"kingdom_savior": {
		"title": "Savior of the Kingdom",
		"epilogue": "When the fortress darkened the sky, you rallied a frightened kingdom. The people remembered that courage did not require a crown—only someone willing to stand first."
	},
	"fortress_conqueror": {
		"title": "Conqueror of the Skies",
		"epilogue": "You claimed the floating fortress and the power within it. From that day forward, every ruler watched the clouds and wondered whether you would arrive as protector or sovereign."
	},
	"kingdom_opportunist": {
		"title": "The Gilded Opportunist",
		"epilogue": "While the kingdom fought for survival, you built a fortune from its abandoned treasures. You became wealthy beyond measure, though some doors closed whenever your name was spoken."
	},
	"world_tree_chosen": {
		"title": "Chosen of the World Tree",
		"epilogue": "You accepted the ancient gift and became something greater—and stranger—than the person who began this journey. The roots still whisper your name beneath the earth."
	},
	"world_tree_guardian": {
		"title": "Guardian of the World Tree",
		"epilogue": "You sealed away a power no mortal was meant to wield. Few understood what you sacrificed, but generations lived safely beneath branches that never again stirred."
	},
	"outcast_king_below": {
		"title": "Sovereign of the Forgotten",
		"epilogue": "You took the Cinder Throne, and the people cast out by the surface built a realm that would never again ask permission to exist."
	},
	"outcast_free_roads": {
		"title": "Breaker of the Cinder Throne",
		"epilogue": "You broke the throne and left the hidden city governed by promises freely made rather than laws imposed from above."
	},
	"outcast_city_sealed": {
		"title": "Keeper of the Hidden Mile",
		"epilogue": "You sealed the city beneath the road, preserving two worlds by ensuring neither could easily reach the other."
	},
	"healer_miracle": {
		"title": "The Miracle of the Red Bells",
		"epilogue": "The final fever broke before dawn. The valley remembered the healer who refused to decide that anyone was beyond saving."
	},
	"healer_hard_mercy": {
		"title": "Bearer of Hard Mercy",
		"epilogue": "You saved those who could be saved and carried the names of the others long after the red bells fell silent."
	},
	"healer_burned_plague": {
		"title": "The Cleansing Flame",
		"epilogue": "The plague ended in fire. Distant villages survived, while the valley argued for generations about the price you chose."
	},
	"witch_coven_reborn": {
		"title": "Keeper of the Restored Moon",
		"epilogue": "You returned the stolen moon and founded a coven whose power was shared rather than hoarded."
	},
	"witch_moon_bound": {
		"title": "The Moon-Bound Witch",
		"epilogue": "You bound the moon to your will, and every night thereafter carried a trace of your ambition."
	},
	"witch_night_broken": {
		"title": "Breaker of the Long Night",
		"epilogue": "You shattered the old spell and allowed an ordinary dawn to reach lands that had forgotten its warmth."
	},
	"noble_crown_restored": {
		"title": "Restorer of the Crown",
		"epilogue": "You returned the crown under new oaths, proving that tradition could survive only by answering to the people it ruled."
	},
	"noble_council_founded": {
		"title": "Founder of the Common Council",
		"epilogue": "You replaced the empty throne with a council whose arguments were loud, imperfect, and finally shared."
	},
	"noble_crown_claimed": {
		"title": "The Unbidden Sovereign",
		"epilogue": "You claimed the crown yourself and ended the realm's uncertainty with an authority no rival could ignore."
	},
	"hunter_wild_guardian": {
		"title": "Guardian of the Trackless Beast",
		"epilogue": "You freed the ancient guardian and accepted the burden of protecting everything that lived beyond the mapped roads."
	},
	"hunter_great_trophy": {
		"title": "Hunter of the Impossible",
		"epilogue": "You returned with a trophy no storyteller could exaggerate, though the silent forest never forgave the loss."
	},
	"hunter_truce": {
		"title": "Speaker for the Wild Boundary",
		"epilogue": "You drew a boundary between village and wilderness and taught both sides what would happen if they crossed it."
	},
	"gambler_fate_won": {
		"title": "Winner of the Final Hand",
		"epilogue": "You played the perfect hand and walked away owning futures that fate itself had expected to keep."
	},
	"gambler_house_broken": {
		"title": "Breaker of the House",
		"epilogue": "You exposed the dealer and returned stolen possibilities to people who had forgotten their lives could change."
	},
	"gambler_walked_away": {
		"title": "The One Who Folded Victory",
		"epilogue": "You folded a winning hand and left the house powerless, proving that freedom was worth more than its greatest prize."
	},
	"orphan_found_family": {
		"title": "Keeper of the Open Doors",
		"epilogue": "The manor became a refuge whose doors never closed to anyone the road had abandoned."
	},
	"orphan_hidden_home": {
		"title": "Guardian of the Hidden Household",
		"epilogue": "You erased the household from every map and gave its family the rare safety of being impossible to find."
	},
	"orphan_road_family": {
		"title": "Leader of the Road Family",
		"epilogue": "The household abandoned its walls and became a traveling family whose campfires appeared wherever someone needed room."
	},
	"dragon_keeper_skybound": {
		"title": "Keeper Beyond the Storm",
		"epilogue": "You flew beyond the known sky beside the elder dragon, becoming a legend glimpsed only between thunderheads."
	},
	"dragon_keeper_sanctuary": {
		"title": "Founder of the Dragon Sanctuary",
		"epilogue": "The valley became a sanctuary where dragons and mortals learned the difficult work of living without mastery."
	},
	"dragon_keeper_last_scale": {
		"title": "Bearer of the Elder's Memory",
		"epilogue": "You accepted the elder's final scale and carried its memory into an age that would never see its like again."
	},
	"world_tree_wanderer": {
		"title": "The One Who Walked Away",
		"epilogue": "You refused the promise of unimaginable power. Some called the choice wisdom and others called it fear, but the road remained yours—and you continued down it freely."
	}
}


func build_summary(
	hero: Dictionary,
	gold: int,
	greed: int,
	popularity: int,
	flags: Array,
	journey: Array[Dictionary],
	elapsed_days: int
) -> Dictionary:
	var ending: Dictionary = _find_ending(flags)
	var trait_catalog = LEGEND_TRAIT_CATALOG.new()
	return {
		"ending_id": str(ending.id),
		"title": ending.title,
		"hero_title": str(hero.get("title", "Unknown Hero")),
		"epilogue": str(ending.epilogue) + "\n\n" + _build_legacy_text(gold, greed, popularity),
		"gold": gold,
		"greed": greed,
		"popularity": popularity,
		"journey_length": JourneyClock.format_duration(elapsed_days),
		"traits": trait_catalog.format_traits(flags),
		"journey": _build_journey_text(journey)
	}


func _find_ending(flags: Array) -> Dictionary:
	for ending_flag in ENDINGS:
		if flags.has(ending_flag):
			var ending: Dictionary = ENDINGS[ending_flag].duplicate(true)
			ending["id"] = ending_flag
			return ending
	return {
		"id": "unwritten_legend",
		"title": "An Unwritten Legend",
		"epilogue": "Your journey ended in a way no chronicler expected."
	}


func get_ending_definitions() -> Array[Dictionary]:
	var definitions: Array[Dictionary] = []
	for ending_id in ENDINGS:
		var required_hero := str(ENDING_HERO_REQUIREMENTS.get(ending_id, ""))
		if !required_hero.is_empty() && !ProgressionManager.is_hero_unlocked(required_hero):
			continue
		definitions.append({
			"id": str(ending_id),
			"title": str(ENDINGS[ending_id].title)
		})
	return definitions


func _build_legacy_text(gold: int, greed: int, popularity: int) -> String:
	var reputation_text: String
	if popularity >= 50:
		reputation_text = "Songs of your deeds traveled farther than you ever did."
	elif popularity >= 15:
		reputation_text = "Most people remembered your name with admiration."
	elif popularity >= 0:
		reputation_text = "Your reputation remained uncertain, shaped by equal parts praise and rumor."
	else:
		reputation_text = "Your name was spoken carefully, and seldom with affection."

	var character_text: String
	if greed >= 35:
		character_text = "Opportunity had become your compass, whatever the cost."
	elif greed >= 10:
		character_text = "You rarely ignored an opportunity to improve your own fortune."
	elif greed > -10:
		character_text = "Ambition and conscience remained in uneasy balance."
	else:
		character_text = "You repeatedly placed others before yourself."

	var fortune_text: String
	if gold >= 100:
		fortune_text = "You ended your travels with a remarkable fortune."
	elif gold >= 30:
		fortune_text = "You ended your travels with enough gold for whatever road came next."
	else:
		fortune_text = "You ended your travels with little gold, but wealth was only one measure of a life."
	return reputation_text + " " + character_text + " " + fortune_text


func _build_journey_text(journey: Array[Dictionary]) -> String:
	var lines: Array[String] = []
	for entry in journey:
		lines.append(
			"• " + str(entry.get("card_title", "Unknown Event"))
			+ " on Day " + str(int(entry.get("started_on_day", 0)) + 1)
			+ ": " + str(entry.get("option_title", "Unknown Choice"))
			+ " (" + JourneyClock.format_duration(
				int(entry.get("time_days", 1))
			) + ")"
		)
	if lines.is_empty():
		return "No deeds were recorded."
	return "\n".join(lines)
