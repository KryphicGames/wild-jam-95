# Relic System

Relics are permanent discoveries that alter the rules of an individual run.
Players select up to three unlocked relics after choosing a hero. A relic first
discovered during a run becomes permanently available immediately. It fills an
empty active slot when possible; if all three slots are occupied, the player
chooses whether to replace one of the relics they currently carry.

## Responsibilities

- `ProgressionManager` owns permanent unlock and ending data.
- `RelicManager` owns relic definitions and the selected starting loadout.
- `RunRelicController` owns active effects and one-use state for the current run.
- `CardManager` applies progression gates and never draws the same card twice in
  one run.

Permanent progression is stored in `user://progression.cfg`. Existing ending
collection data is imported from `user://ending_collection.cfg` so an update
does not discard previously discovered endings.

## Story Unlocks

An option unlocks a relic with an `unlock_relic` effect:

```json
{
  "effects": {
    "gold": 10,
    "unlock_relic": "example_relic",
    "add_flags": ["example_story_resolved"],
    "remove_flags": []
  }
}
```

The card chain remains available in later runs until the relic is earned. Both
the opening event and its callback use the same permanent progression gate:

```json
{
  "trigger": {
    "flags": [],
    "not_flags": [],
    "progression": {
      "not_relics": ["example_relic"]
    }
  }
}
```

Once the relic is successfully saved, every card with that gate leaves the
pool in future runs. Other choices do not permanently retire the story.

## Initial Relics

- Shrine Candle: discounts the first Gold cost by up to 10.
- Wolf's Token: prevents the first Popularity loss.
- Traveler's Ribbon: Popularity gains also reduce Greed by 5.
- Merchant's Ledger: increases Gold gains by half while adding 5 Greed.
- Ashen Coin: Popularity losses also grant Gold.
- Healer's Satchel: helpful Gold costs are reduced.
- Blackthorn Charm: Greed gains also grant Gold.
- Royal Signet: positive Popularity changes are increased.
- Hunter's Compass: wilderness choices grant Gold.
- Loaded Die: Gold gains and costs become larger.
- Family Locket: callback events grant Gold and Popularity.
- Dragon Scale: prevents the first Greed gain.

Relic-adjusted consequences are displayed on choice cards before selection.
One-use relic state is committed only after a valid choice is accepted.

## Unlock Presentation

New relics and heroes are presented in a dedicated celebration before play
continues. Multiple rewards are queued and shown individually, so a hero unlock
cannot hide a relic discovery or vice versa.

When a newly discovered relic would exceed the three-relic limit, the discovery
remains permanently unlocked even if the player declines to equip it. Replacing
a relic only changes the current journey; it never removes permanent progress.

Each relic definition may provide an `unlock_message` and an `image` resource
path. Empty image paths display the artwork placeholder until final art is
available. Hero celebrations reuse the portrait fields from the hero JSON.
