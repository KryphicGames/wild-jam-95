# Event Card Classification

Every event card in `res://cards/` defines a `card_type`. The card loader uses
this field to decide how a card participates in quest pacing.

## Supported Types

- `standalone`: An independent event. It can be drawn whether or not a quest is
  active, provided its normal trigger requirements pass.
- `quest_start`: The first card in a quest. It cannot be drawn while another
  quest is active.
- `quest_step`: A middle card in an active quest. Its trigger flags identify the
  required story branch.
- `quest_end`: A quest finale. Its trigger flags identify when the finale is
  ready, and its choice effects must remove `active_quest`.

## Draw Behavior

The loader first removes every card already drawn during the current run and
cards whose type or triggers make them ineligible. Cards never repeat within a
run. It then chooses uniformly from the remaining cards. As a result, an
eligible quest continuation has the same chance as each eligible standalone
event, allowing unrelated encounters between quest stages.

Quest progression remains flag-driven. A quest-start choice adds
`active_quest` and its branch flag. Quest steps replace branch flags as the
story advances. Every quest-ending choice removes `active_quest` and the
quest's temporary progression flags.

Permanent progression requirements may be added beneath `trigger.progression`.
`relics` requires permanent relic unlocks, while `not_relics` keeps a card in
the pool only until those relics are unlocked. A story opener and its callback
should share the same gate when the entire chain retires after its reward is
earned.

`heroes` requires a permanently unlocked hero and `not_heroes` retires an
unlock storyline once its hero has been earned. Permanent hero requirements do
not require that hero to be active; combine them with a normal `hero_<id>` flag
when a card should be hero-exclusive.

## Hero-Specific Choices

`hero_options` can replace one of a card's three normal options when a matching
hero flag is active. The replacement keeps the three-card layout while making a
familiar event play differently for a particular hero.

An entire hero-owned story uses a top-level `hero_scope` containing the hero's
id. The card loader only permits that card while the named hero is active.
Permanent progression gates still determine whether the content has been
unlocked, but unlocking one hero never gives another hero access to that
hero's personal quests, knowledge, or choices.

```json
{
  "hero_scope": "orphan"
}
```

```json
{
  "hero_options": {
    "hero_hunter": {
      "replace": "pay_boatman",
      "option": {
        "id": "find_the_game_trail",
        "title": "Find the Game Trail",
        "description": "Follow animal tracks to another crossing.",
        "image": "",
        "effects": {
          "gold": 5,
          "greed": 0,
          "popularity": 10,
          "add_flags": ["hunter_found_crossing"],
          "remove_flags": []
        }
      }
    }
  }
}
```

## Choice Requirements

An option may define requirements that are checked in addition to whether the
player can afford its Gold cost. Unavailable choices remain visible but cannot
be selected, allowing the finale to show how earlier quest decisions opened or
closed different paths.

```json
{
  "requirements": {
    "any_flags": ["dragon_protected", "dragon_pursued"],
    "not_flags": ["dragon_abandoned"],
    "stats": {
      "popularity": {"min": 10}
    }
  },
  "locked_reason": "Your history with the dragon does not support this path."
}
```

- `flags`: every listed flag must be present.
- `any_flags`: at least one listed flag must be present.
- `not_flags`: none of the listed flags may be present.
- `stats`: each named stat may specify a `min`, a `max`, or both.
- `locked_reason`: optional player-facing text explaining why the choice is
  unavailable.

An option may also define `result`. This is the short narrative shown during
the resolution beat after the player makes that choice. If omitted, the option
description is used instead.

Every option defines a positive `time_days` value. This is the exact amount of
in-world time the choice consumes. The choice card shows that commitment before
selection, the journey clock advances by it, and the final legend records both
the total journey length and when each deed occurred.

The calendar uses seven-day weeks, thirty-day months, and twelve-month years.
Exact days remain the stored source of truth; larger units are presentation.

Callback prose may include `{time_since_origin}`. At runtime, it becomes the
actual time since the earlier choice that selected the callback variant, such
as `the following day`, `a fortnight later`, or `2 months and 1 week later`.
Use `{journey_duration}` when prose should refer to the total time spent on the
current journey.

## Callback Variants

A callback card can use `trigger.any_flags` when any one of several earlier
decisions should make it eligible. Unlike `trigger.flags`, which requires every
listed flag, `any_flags` requires at least one match.

The optional `variants` object maps an earlier flag to replacement card fields.
When the card is drawn, the loader copies fields such as `title`, `description`,
and `options` from the first matching variant. Keep `options` on the main card
only when every branch should offer the same choices. Put an `options` array in
each variant when earlier decisions require genuinely different follow-ups.

```json
{
  "trigger": {
    "flags": [],
    "any_flags": ["helped_orphan", "ignored_orphan"],
    "not_flags": []
  },
  "variants": {
    "helped_orphan": {
      "title": "A Promise Remembered",
      "description": "The child returns to thank you."
    },
    "ignored_orphan": {
      "title": "The Child You Left Behind",
      "description": "The child remembers being abandoned."
    }
  }
}
```
