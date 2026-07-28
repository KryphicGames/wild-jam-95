class_name OptionCardView
extends SelectableAnimatedCardView

signal option_selected(option_id: String)

const STAT_DISPLAY_NAMES := {
	"gold": "Gold",
	"greed": "Greed",
	"popularity": "Popularity"
}
const POSITIVE_MODIFIER_COLOR := "#2f6b32"
const NEGATIVE_MODIFIER_COLOR := "#8a2d28"

@onready var title_label: Label = $Margin/Contents/Title
@onready var margin: MarginContainer = $Margin
@onready var contents: VBoxContainer = $Margin/Contents
@onready var option_image: TextureRect = $Margin/Contents/Image
@onready var description_label: RichTextLabel = $Margin/Contents/Description
@onready var effects_label: RichTextLabel = $Margin/Contents/Effects
@onready var duration_label: Label = $Margin/Contents/Duration
@onready var modifiers_label: RichTextLabel = $Margin/Contents/Modifiers
@onready var locked_reason_label: Label = $Margin/Contents/LockedReason
var _option_id := ""
var _is_available := false
var _input_enabled := false
var _dismiss_tween: Tween
var _profile: ReadabilityProfile


func _ready() -> void:
	super()
	selection_requested.connect(_on_selection_requested)


func present(
	option: Dictionary,
	is_available: bool,
	locked_reason: String = "",
	effective_effects: Dictionary = {},
	modifier_notes: Array = []
) -> void:
	_stop_dismiss_tween()
	modulate = Color.WHITE
	scale = Vector2.ONE
	_option_id = str(option.get("id", ""))
	_is_available = is_available
	_input_enabled = false
	title_label.text = str(option.get("title", "Untitled Choice"))
	description_label.text = str(option.get("description", ""))
	var authored_effects: Dictionary = option.get("effects", {})
	var displayed_effects: Dictionary = (
		authored_effects if effective_effects.is_empty() else effective_effects
	)
	effects_label.text = _format_effects(authored_effects, displayed_effects)
	duration_label.text = JourneyClock.format_choice_duration(
		int(option.get("time_days", 1))
	)
	var modifier_text := _format_modifier_notes(modifier_notes)
	modifiers_label.text = modifier_text
	modifiers_label.visible = !modifier_text.is_empty()
	_set_image(str(option.get("image", "")))
	tooltip_text = "" if _is_available else locked_reason
	locked_reason_label.text = (
		"" if _is_available else "Unavailable: " + locked_reason
	)
	locked_reason_label.visible = !_is_available
	_update_selection_state()
	show()
	await _resize_to_content()


func apply_readability_profile(profile: ReadabilityProfile) -> void:
	_profile = profile
	margin.add_theme_constant_override("margin_left", profile.content_margin)
	margin.add_theme_constant_override("margin_top", profile.content_margin)
	margin.add_theme_constant_override("margin_right", profile.content_margin)
	margin.add_theme_constant_override("margin_bottom", profile.content_margin)
	contents.add_theme_constant_override("separation", profile.content_separation)
	_resize_to_content.call_deferred()


func clear_option() -> void:
	_stop_dismiss_tween()
	_option_id = ""
	_is_available = false
	_input_enabled = false
	effects_label.text = ""
	duration_label.text = ""
	modifiers_label.text = ""
	modifiers_label.hide()
	option_image.texture = null
	modulate = Color.WHITE
	locked_reason_label.hide()
	tooltip_text = ""
	_update_selection_state()
	hide()


func begin_dismiss() -> void:
	set_input_enabled(false)
	_stop_dismiss_tween()
	if SettingsManager.settings.reduced_motion:
		hide()
		return
	var dismiss_duration := SettingsManager.get_motion_duration(0.16)
	_dismiss_tween = create_tween()
	_dismiss_tween.set_trans(Tween.TRANS_QUAD)
	_dismiss_tween.set_ease(Tween.EASE_IN)
	_dismiss_tween.tween_property(self, "modulate:a", 0.0, dismiss_duration)
	_dismiss_tween.parallel().tween_property(
		self,
		"scale",
		Vector2(0.96, 0.96),
		dismiss_duration
	)
	_dismiss_tween.tween_callback(hide)


func set_input_enabled(enabled: bool) -> void:
	_input_enabled = enabled
	_update_selection_state()


func _on_selection_requested() -> void:
	if _option_id.is_empty() || !is_selection_enabled():
		return
	option_selected.emit(_option_id)


func _update_selection_state() -> void:
	set_selection_enabled(
		_input_enabled && _is_available && !_option_id.is_empty()
	)


func _get_front_modulate() -> Color:
	return Color.WHITE if _is_available else Color(0.5, 0.5, 0.5, 1.0)


func _format_effects(
	authored_effects: Dictionary,
	effective_effects: Dictionary
) -> String:
	var summaries: Array[String] = []
	for stat_name in STAT_DISPLAY_NAMES:
		var authored_change := int(authored_effects.get(stat_name, 0))
		var change := int(effective_effects.get(stat_name, 0))
		var summary := _format_stat_change(stat_name, change, authored_change)
		if summary.is_empty():
			continue
		summaries.append(summary)

	if summaries.is_empty():
		summaries.append("No stat change")
	return "\n".join(summaries)


func _format_stat_change(
	stat_name: String,
	change: int,
	authored_change: int
) -> String:
	var display_name := str(STAT_DISPLAY_NAMES[stat_name])
	var summary := ""
	if change == 0 && authored_change != 0:
		summary = "No " + display_name + " change"
	elif change > 0:
		summary = "Gain " + str(change) + " " + display_name
	elif change < 0:
		summary = "Lose " + str(abs(change)) + " " + display_name

	if summary.is_empty() || change == authored_change:
		return summary

	var modifier_is_positive := (
		change < authored_change
		if stat_name == "greed"
		else change > authored_change
	)
	var color := (
		POSITIVE_MODIFIER_COLOR
		if modifier_is_positive
		else NEGATIVE_MODIFIER_COLOR
	)
	return "[color=" + color + "]" + summary + "[/color]"


func _format_modifier_notes(modifier_notes: Array) -> String:
	var lines: Array[String] = []
	for note in modifier_notes:
		if !(note is ModifierNote):
			continue
		var modifier_note := note as ModifierNote
		var color := (
			POSITIVE_MODIFIER_COLOR
			if modifier_note.tone == ModifierNote.Tone.POSITIVE
			else NEGATIVE_MODIFIER_COLOR
		)
		lines.append(
			"[color=" + color + "]- " + modifier_note.text + "[/color]"
		)
	return "\n".join(lines)


func _set_image(image_path: String) -> void:
	if image_path.is_empty():
		option_image.texture = null
		option_image.hide()
		return

	var loaded_texture := load(image_path) as Texture2D
	if loaded_texture == null:
		option_image.texture = null
		option_image.hide()
		return

	option_image.texture = loaded_texture
	option_image.show()


func _stop_dismiss_tween() -> void:
	if _dismiss_tween != null && _dismiss_tween.is_valid():
		_dismiss_tween.kill()
	_dismiss_tween = null


func _resize_to_content() -> void:
	if _profile == null || !is_inside_tree():
		return
	await CardContentSizer.resize_to_content(
		self,
		margin,
		description_label,
		_profile.option_card_width,
		_profile.option_card_minimum_height
	)
