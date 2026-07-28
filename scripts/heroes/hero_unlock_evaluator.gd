class_name HeroUnlockEvaluator
extends RefCounted

const CONDITIONS := {
	"outcast": "Finish a legend with -25 Popularity or less.",
	"healer": "Collect the Shrine Candle, Wolf's Token, and Traveler's Ribbon.",
	"witch": "Accept the World Tree's forbidden transformation.",
	"noble": "Save the kingdom while holding at least 40 Popularity.",
	"hunter": "Collect Wolf's Token by bringing the pack's story to a peaceful end.",
	"gambler": "Finish a legend with at least 120 Gold and 25 Greed.",
	"orphan": "Offer the returning orphan a permanent place beside you.",
	"dragon_keeper": "Defend the colossal dragon or become its master."
}


func evaluate(game, run_is_complete: bool) -> Array[String]:
	var unlocked_ids: Array[String] = []
	_try_unlock(unlocked_ids, "healer", (
		ProgressionManager.is_relic_unlocked("shrine_candle")
		&& ProgressionManager.is_relic_unlocked("wolf_token")
		&& ProgressionManager.is_relic_unlocked("travelers_ribbon")
	))
	_try_unlock(unlocked_ids, "witch", game.flags.has("world_tree_chosen"))
	_try_unlock(unlocked_ids, "noble", (
		game.flags.has("kingdom_savior") && int(game.popularity) >= 40
	))
	_try_unlock(unlocked_ids, "hunter", (
		ProgressionManager.is_relic_unlocked("wolf_token")
	))
	_try_unlock(unlocked_ids, "orphan", game.flags.has("orphan_bond"))
	_try_unlock(unlocked_ids, "dragon_keeper", (
		game.flags.has("dragon_defender") || game.flags.has("dragon_master")
	))
	if run_is_complete:
		_try_unlock(unlocked_ids, "outcast", int(game.popularity) <= -25)
		_try_unlock(unlocked_ids, "gambler", (
			int(game.gold) >= 120 && int(game.greed) >= 25
		))
	return unlocked_ids


func get_unlock_hint(hero_id: String) -> String:
	return str(CONDITIONS.get(hero_id, "Its path has not yet been revealed."))


func _try_unlock(unlocked_ids: Array[String], hero_id: String, achieved: bool) -> void:
	if achieved && ProgressionManager.unlock_hero(hero_id):
		unlocked_ids.append(hero_id)
