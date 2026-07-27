# Settings System

Player settings are represented by `GameSettings`, persisted by `SettingsStore`,
and applied by the `SettingsManager` autoload. UI scenes should read and update
settings through `SettingsManager` rather than accessing `user://settings.cfg`
directly.

## Persisted Settings

- Audio: Master, Music, and SFX volume percentages.
- Display: window mode, windowed resolution, and VSync.
- Accessibility: text size, interface scale, reduced motion, and animation speed.

The configuration is saved to `user://settings.cfg`. Audio and accessibility
changes save immediately. Display changes are previewed and only saved after the
player confirms them; an unconfirmed preview automatically reverts.

Game progression is intentionally separate from preferences. **Reset Game
Progress** removes `user://progression.cfg` and the legacy ending collection
after an explicit warning, while preserving `user://settings.cfg`. This resets
relics, endings, and future hero or card unlocks without changing accessibility,
audio, or display choices.

## Audio Routing

`default_bus_layout.tres` defines the `Master`, `Music`, and `SFX` buses.
Scene music players use `Music`, while sounds created by `AudioManager` use
`SFX`. Both child buses send to `Master`.

## Motion Preferences

Code that creates a tween should pass its normal duration through
`SettingsManager.get_motion_duration()`. Shared `AnimationPlayer` transitions
should be started through `SettingsManager.play_animation()`. Reduced motion
uses immediate state changes where card movement or fades would otherwise be
prominent.

## Text Size

`SettingsManager` scales the engine fallback font size and explicit font-size
overrides. It records every control's original override as metadata so changing
between text-size options does not compound the scale. Gameplay cards also use
a matching `ReadabilityProfile`, which coordinates card widths, minimum heights,
padding, and spacing with the selected text size. Card descriptions determine
their rendered height; the options region scrolls when its cards are taller than
the available board space.

## Interface Scale

Interface scale changes the root window's content scale independently of text
size. Compact provides more usable screen space, Standard uses the reference
canvas as designed, and Large increases the whole interface while remaining
within the supported 16:9 layout.

## Responsive Gameplay Layout

The project uses a 1920 x 1080 reference canvas with `canvas_items` stretching
and an expanded aspect ratio. The gameplay board has a centered maximum design
size of 1600 x 900, leaving additional background visible on ultrawide displays.
The board includes outer margins for mobile safe areas and keeps oversized card
content in the options viewport rather than clipping text inside a card.

Gameplay card artwork is assembled from modular regions sampled from each
original card texture. Corners scale uniformly, edges stretch along only their
length, and the textured center preserves its proportions while cropping to
fill. This keeps the visible artwork, interactive card bounds, and text layout
on the same rectangle without stretching the complete flattened image.
