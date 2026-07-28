# Hero JSON Format

Hero definitions are stored as individual `.json` files in `res://heroes/`.
Each file describes one selectable hero and their starting state. Runtime event
choices do not modify these files.

## Example

```json
{
  "id": "scholar",
  "title": "The Scholar",
  "description": "A short description shown during hero selection.",
  "image": "res://assets/textures/ScholarIdleAnim.png",
  "image_region": {
    "x": 0,
    "y": 0,
    "width": 16,
    "height": 16
  },
  "starting_stats": {
    "gold": 15,
    "greed": 0,
    "popularity": 10
  },
  "starting_flags": [
    "hero_scholar"
  ],
  "unlock_hint": "Available from the beginning.",
  "unlock_message": "The Scholar has opened their research to your cause.",
  "ability": "Measured Mind: choices that increase Greed gain up to 5 less.",
  "drawback": "Limited Means: you begin with less Gold than other heroes."
}
```

## Fields

- `id`: Unique, stable identifier. Use lowercase letters, numbers, and underscores.
- `title`: Name displayed to the player.
- `description`: Selection-screen description of the hero.
- `image`: Godot resource path for a portrait. Use an empty string when unavailable.
- `image_region`: Optional rectangular crop when `image` is a sprite sheet. Its
  `x`, `y`, `width`, and `height` values are measured in source-image pixels.
- `starting_stats`: Numeric starting values for `gold`, `greed`, and `popularity`.
- `starting_flags`: Story flags copied into the new run. A `hero_<id>` flag lets
  event cards target a particular hero.
- `unlock_hint`: The accomplishment shown while the hero is locked.
- `unlock_message`: Optional story line shown in the hero-unlock celebration.
  When omitted, the game uses a generic message.
- `ability`: The hero's beneficial rule, displayed on their roster card.
- `drawback`: The hero's balancing limitation, displayed beside the ability.

## Requirements

- Knight, Merchant, and Scholar form the default roster. Other valid heroes
  remain visible but unavailable until `ProgressionManager` records their unlock.
- Hero IDs must be unique across all files.
- Every required field and starting stat must be present.
- Starting flags must be non-empty strings.
- A non-empty image path must refer to an existing Godot resource.

The unlock celebration uses the same `image` and optional `image_region` as the
hero roster. Adding final portrait art therefore updates both screens.

Invalid definitions are logged and excluded from the roster.

## Content Progression

The hero roster always displays every valid definition in the intentional order
declared by `HeroLoader`. Locked cards are greyed out and show their unlock clue.
An unlocked hero enables three kinds of content:

- A hero-exclusive main quest with three possible endings.
- A global side-story and callback chain.
- A global relic-discovery chain that retires after its relic is collected.

Cards use `trigger.progression.heroes` to require a permanent hero unlock and a
normal `hero_<id>` run flag when they should only appear while playing that hero.
