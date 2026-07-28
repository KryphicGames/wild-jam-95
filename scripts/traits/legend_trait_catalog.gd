class_name LegendTraitCatalog
extends RefCounted

const TRAITS: Dictionary = {
	"helped_orphan": {"name": "Sheltering Hand", "description": "You stayed when a child needed someone."},
	"ignored_orphan": {"name": "Averted Eyes", "description": "You left a helpless child beside the road."},
	"saved_wolf": {"name": "Wolf's Trust", "description": "A wild creature remembers your mercy."},
	"killed_wolf": {"name": "Pack's Ire", "description": "The wilderness remembers the blood you spilled."},
	"honored_shrine": {"name": "Shrine's Blessing", "description": "An ancient presence accepted your respect."},
	"desecrated_shrine": {"name": "Shrine's Curse", "description": "Something sacred follows your footsteps."},
	"opened_mysterious_box": {"name": "Shadow-Touched", "description": "The box opened something within your shadow."},
	"returned_mysterious_box": {"name": "A Favor Owed", "description": "A hooded stranger remembers your restraint."},
	"returned_ring": {"name": "Honest Finder", "description": "You returned something precious to its owner."},
	"kept_ring": {"name": "Keeper of the Ring", "description": "A lost heirloom remained in your possession."},
	"traded_fairly": {"name": "Fair Dealer", "description": "Merchants remember that your word has value."},
	"robbed_merchant": {"name": "Marked by Merchants", "description": "Traders warn one another when you approach."},
	"orphan_bond": {"name": "Found Family", "description": "The child you helped became part of your legend."},
	"orphan_informant": {"name": "Eyes on the Road", "description": "A young ally listens for dangers ahead."},
	"orphan_rejected": {"name": "Twice Abandoned", "description": "You turned away the same child a second time."},
	"wolf_pack_allies": {"name": "Friend of the Pack", "description": "The wolf pack now answers your call."},
	"outwitted_pack": {"name": "Pack-Clever", "description": "You escaped the wolves through cunning."},
	"avoided_wolf_pack": {"name": "Wary Traveler", "description": "You learned when survival meant choosing another road."},
	"shrine_reconciled": {"name": "Shrine-Keeper", "description": "Your bond with the ancient shrine was renewed."},
	"shrine_relic_claimed": {"name": "Relic Bearer", "description": "You carry a relic claimed from sacred ground."},
	"shrine_connection_broken": {"name": "Forsaken by the Shrine", "description": "The ancient presence has withdrawn its favor."},
	"box_mystery_faced": {"name": "Shadow-Faced", "description": "You confronted the mystery that once escaped its box."},
	"shadow_contract_expanded": {"name": "Deeply Shadow-Bound", "description": "Your agreement with the shadow grew stronger."},
	"box_secret_sold": {"name": "Seller of Secrets", "description": "You found a buyer for knowledge best left hidden."},
	"ring_thanks_accepted": {"name": "Gratitude Accepted", "description": "You allowed an honest deed to be honestly rewarded."},
	"ring_reward_refused": {"name": "Reward Refused", "description": "You asked no payment for returning what was not yours."},
	"ring_favor_requested": {"name": "A Favor Remembered", "description": "You turned a family's gratitude into a promise."},
	"ring_sale_confessed": {"name": "A Costly Confession", "description": "You admitted selling the heirloom and paid for the harm."},
	"ring_reclaimed_for_family": {"name": "Heirloom Redeemed", "description": "You bought back the ring and returned it to its family."},
	"ring_blame_shifted": {"name": "Passing the Blame", "description": "You made the jeweler answer for your own decision."},
	"kept_ring_returned": {"name": "Late Honesty", "description": "You returned the ring when its owner finally confronted you."},
	"ring_fee_demanded": {"name": "Paid Honesty", "description": "You required a reward before surrendering the heirloom."},
	"ring_ownership_claimed": {"name": "Unyielding Keeper", "description": "You refused to surrender the ring when challenged."},
	"merchant_trust_earned": {"name": "Trusted Trader", "description": "A merchant placed their confidence in your judgment."},
	"merchant_favor_claimed": {"name": "Favor Collected", "description": "You knew exactly when to call in an old debt."},
	"merchant_avoided": {"name": "Trade-Wary", "description": "Experience taught you to walk past a tempting offer."},
	"kept_dragon_egg": {"name": "Bearer of the Egg", "description": "A dragon's future travels in your care."},
	"sold_dragon_egg": {"name": "Seller of the Egg", "description": "You placed a price on a dragon's future."},
	"destroyed_dragon_egg": {"name": "Dragon's Bane", "description": "Your hand ended one dragon and awakened another."},
	"dragon_protected": {"name": "Dragon's Guardian", "description": "You raised a feared creature with protection."},
	"dragon_trained": {"name": "Dragon Trainer", "description": "The dragon learned to recognize your command."},
	"accepted_bargain": {"name": "Witch-Bound", "description": "A bargain ties your fate to forbidden knowledge."},
	"stole_spellbook": {"name": "Spellbook Thief", "description": "Stolen magic whispers from your belongings."},
	"refused_witch": {"name": "Unbent", "description": "You refused power when it was freely offered."},
	"accepted_summons": {"name": "Called by the Crown", "description": "The kingdom placed its crisis before you."},
	"refused_summons": {"name": "Crown-Defier", "description": "You refused the command of a desperate kingdom."},
	"challenger_mentored": {"name": "Honorable Mentor", "description": "You taught strength without humiliation."},
	"stars_understood": {"name": "Reader of Stars", "description": "You completed knowledge lost to generations."},
	"auction_exposed": {"name": "Honest Broker", "description": "You used a merchant's eye to expose corruption."},
	"auction_manipulated": {"name": "Market Maker", "description": "You bent an auction to serve your own fortune."},
	"challenger_defeated": {"name": "Proven Champion", "description": "You answered a challenge with undeniable strength."},
	"challenge_refused": {"name": "Above the Challenge", "description": "You refused to let pride choose your battle."},
	"observatory_preserved": {"name": "Keeper of Knowledge", "description": "You protected an observatory for future scholars."},
	"star_charts_sold": {"name": "Dealer in Discovery", "description": "You put a price on the secrets of the stars."},
	"petitioners_advised": {"name": "Counselor to the People", "description": "Ordinary people trusted your learned judgment."},
	"magistrate_endorsed": {"name": "Voice of Authority", "description": "Your counsel strengthened the local magistrate."},
	"magistrate_opposed": {"name": "People's Advocate", "description": "You challenged authority on behalf of petitioners."},
	"gilded_bargain": {"name": "Gilded Pact", "description": "You accepted wealth with an uncertain price."},
	"gilded_door_looted": {"name": "Fortune-Taker", "description": "You seized the riches beyond the gilded door."},
	"gilded_door_refused": {"name": "Untempted", "description": "You left extraordinary wealth untouched."},
	"dragon_defender": {"name": "Legendary Guardian", "description": "You stood between a dragon and the realm."},
	"dragon_master": {"name": "Dragon Master", "description": "A colossal dragon answered your command."},
	"dragon_thief": {"name": "Hoard-Thief", "description": "You escaped with a dragon's fortune."},
	"kingdom_savior": {"name": "Kingdom's Shield", "description": "You rallied a realm beneath a darkened sky."},
	"fortress_conqueror": {"name": "Sky Sovereign", "description": "You claimed a fortress from the clouds."},
	"kingdom_opportunist": {"name": "Gilded Opportunist", "description": "You found fortune while a kingdom burned."},
	"world_tree_chosen": {"name": "World Tree's Chosen", "description": "Ancient power transformed your legend."},
	"world_tree_guardian": {"name": "Keeper of the Seal", "description": "You bound a power no mortal should wield."},
	"outcast_king_below": {"name": "Cinder Sovereign", "description": "Your final choice gave this legend a shape that will be remembered."},
	"outcast_free_roads": {"name": "Thronebreaker", "description": "Your final choice gave this legend a shape that will be remembered."},
	"outcast_city_sealed": {"name": "Hidden Mile Keeper", "description": "Your final choice gave this legend a shape that will be remembered."},
	"healer_miracle": {"name": "Miracle Worker", "description": "Your final choice gave this legend a shape that will be remembered."},
	"healer_hard_mercy": {"name": "Hard Mercy", "description": "Your final choice gave this legend a shape that will be remembered."},
	"healer_burned_plague": {"name": "Plague Burner", "description": "Your final choice gave this legend a shape that will be remembered."},
	"witch_coven_reborn": {"name": "Coven Reborn", "description": "Your final choice gave this legend a shape that will be remembered."},
	"witch_moon_bound": {"name": "Moon-Bound", "description": "Your final choice gave this legend a shape that will be remembered."},
	"witch_night_broken": {"name": "Nightbreaker", "description": "Your final choice gave this legend a shape that will be remembered."},
	"noble_crown_restored": {"name": "Crown Restorer", "description": "Your final choice gave this legend a shape that will be remembered."},
	"noble_council_founded": {"name": "Council Founder", "description": "Your final choice gave this legend a shape that will be remembered."},
	"noble_crown_claimed": {"name": "Crown Claimed", "description": "Your final choice gave this legend a shape that will be remembered."},
	"hunter_wild_guardian": {"name": "Wild Guardian", "description": "Your final choice gave this legend a shape that will be remembered."},
	"hunter_great_trophy": {"name": "Impossible Hunter", "description": "Your final choice gave this legend a shape that will be remembered."},
	"hunter_truce": {"name": "Boundary Speaker", "description": "Your final choice gave this legend a shape that will be remembered."},
	"gambler_fate_won": {"name": "Fate's Winner", "description": "Your final choice gave this legend a shape that will be remembered."},
	"gambler_house_broken": {"name": "Housebreaker", "description": "Your final choice gave this legend a shape that will be remembered."},
	"gambler_walked_away": {"name": "Victory Folded", "description": "Your final choice gave this legend a shape that will be remembered."},
	"orphan_found_family": {"name": "Open-Door Keeper", "description": "Your final choice gave this legend a shape that will be remembered."},
	"orphan_hidden_home": {"name": "Hidden Household", "description": "Your final choice gave this legend a shape that will be remembered."},
	"orphan_road_family": {"name": "Road Family", "description": "Your final choice gave this legend a shape that will be remembered."},
	"dragon_keeper_skybound": {"name": "Skybound Keeper", "description": "Your final choice gave this legend a shape that will be remembered."},
	"dragon_keeper_sanctuary": {"name": "Sanctuary Founder", "description": "Your final choice gave this legend a shape that will be remembered."},
	"dragon_keeper_last_scale": {"name": "Elder's Memory", "description": "Your final choice gave this legend a shape that will be remembered."},
	"outcast_side_bonded": {"name": "Outcast's Lasting Bond", "description": "You treated a returning connection as the beginning of something lasting."},
	"outcast_side_rewarded": {"name": "Outcast's Reward", "description": "You allowed an old story to end with a practical reward."},
	"outcast_side_released": {"name": "Outcast's Legacy", "description": "You sent someone forward to carry the lesson into another life."},
	"outcast_relic_claimed": {"name": "Ashen Coin Bearer", "description": "A story-earned relic became part of your continuing legend."},
	"healer_side_bonded": {"name": "Healer's Lasting Bond", "description": "You treated a returning connection as the beginning of something lasting."},
	"healer_side_rewarded": {"name": "Healer's Reward", "description": "You allowed an old story to end with a practical reward."},
	"healer_side_released": {"name": "Healer's Legacy", "description": "You sent someone forward to carry the lesson into another life."},
	"healer_relic_claimed": {"name": "Satchel Bearer", "description": "A story-earned relic became part of your continuing legend."},
	"witch_side_bonded": {"name": "Witch's Lasting Bond", "description": "You treated a returning connection as the beginning of something lasting."},
	"witch_side_rewarded": {"name": "Witch's Reward", "description": "You allowed an old story to end with a practical reward."},
	"witch_side_released": {"name": "Witch's Legacy", "description": "You sent someone forward to carry the lesson into another life."},
	"witch_relic_claimed": {"name": "Blackthorn-Bound", "description": "A story-earned relic became part of your continuing legend."},
	"noble_side_bonded": {"name": "Noble's Lasting Bond", "description": "You treated a returning connection as the beginning of something lasting."},
	"noble_side_rewarded": {"name": "Noble's Reward", "description": "You allowed an old story to end with a practical reward."},
	"noble_side_released": {"name": "Noble's Legacy", "description": "You sent someone forward to carry the lesson into another life."},
	"noble_relic_claimed": {"name": "Signet Bearer", "description": "A story-earned relic became part of your continuing legend."},
	"hunter_side_bonded": {"name": "Hunter's Lasting Bond", "description": "You treated a returning connection as the beginning of something lasting."},
	"hunter_side_rewarded": {"name": "Hunter's Reward", "description": "You allowed an old story to end with a practical reward."},
	"hunter_side_released": {"name": "Hunter's Legacy", "description": "You sent someone forward to carry the lesson into another life."},
	"hunter_relic_claimed": {"name": "Compass Bearer", "description": "A story-earned relic became part of your continuing legend."},
	"gambler_side_bonded": {"name": "Gambler's Lasting Bond", "description": "You treated a returning connection as the beginning of something lasting."},
	"gambler_side_rewarded": {"name": "Gambler's Reward", "description": "You allowed an old story to end with a practical reward."},
	"gambler_side_released": {"name": "Gambler's Legacy", "description": "You sent someone forward to carry the lesson into another life."},
	"gambler_relic_claimed": {"name": "Loaded Fortune", "description": "A story-earned relic became part of your continuing legend."},
	"orphan_side_bonded": {"name": "Orphan's Lasting Bond", "description": "You treated a returning connection as the beginning of something lasting."},
	"orphan_side_rewarded": {"name": "Orphan's Reward", "description": "You allowed an old story to end with a practical reward."},
	"orphan_side_released": {"name": "Orphan's Legacy", "description": "You sent someone forward to carry the lesson into another life."},
	"orphan_relic_claimed": {"name": "Locket Keeper", "description": "A story-earned relic became part of your continuing legend."},
	"dragon_keeper_side_bonded": {"name": "Dragon Keeper's Lasting Bond", "description": "You treated a returning connection as the beginning of something lasting."},
	"dragon_keeper_side_rewarded": {"name": "Dragon Keeper's Reward", "description": "You allowed an old story to end with a practical reward."},
	"dragon_keeper_side_released": {"name": "Dragon Keeper's Legacy", "description": "You sent someone forward to carry the lesson into another life."},
	"dragon_keeper_relic_claimed": {"name": "Scale-Blessed", "description": "A story-earned relic became part of your continuing legend."},
	"world_tree_wanderer": {"name": "The One Who Left", "description": "You walked away from unimaginable power."}
}


func get_visible_traits(flags: Array, maximum_count: int = 4) -> Array:
	var visible_traits: Array = []
	for flag_index in range(flags.size() - 1, -1, -1):
		var flag_name: String = str(flags[flag_index])
		if !TRAITS.has(flag_name):
			continue
		var trait_data: Dictionary = TRAITS[flag_name].duplicate(true)
		trait_data["flag"] = flag_name
		visible_traits.append(trait_data)
		if visible_traits.size() >= maximum_count:
			break
	return visible_traits


func format_traits(flags: Array, maximum_count: int = 4) -> String:
	var lines: Array[String] = []
	for trait_data in get_visible_traits(flags, maximum_count):
		lines.append(
			"[b]" + str(trait_data.get("name", "Unknown Trait")) + "[/b]\n"
			+ str(trait_data.get("description", ""))
		)
	return "\n\n".join(lines)
