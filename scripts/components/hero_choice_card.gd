class_name HeroChoiceCard
extends SelectableAnimatedCardView

signal hero_selected(hero_id: String)

@onready var portrait: HeroPortraitView = $Margin/Contents/Portrait
@onready var margin: MarginContainer = $Margin
@onready var contents: VBoxContainer = $Margin/Contents
@onready var title_label: Label = $Margin/Contents/Title
@onready var description_label: RichTextLabel = $Margin/Contents/Description
@onready var ability_label: Label = $Margin/Contents/Ability
@onready var drawback_label: Label = $Margin/Contents/Drawback
@onready var unlock_clue_label: Label = $Margin/Contents/UnlockClue
@onready var stats_container: VBoxContainer = $Margin/Contents/Stats
@onready var gold_label: Label = $Margin/Contents/Stats/Gold
@onready var greed_label: Label = $Margin/Contents/Stats/Greed
@onready var popularity_label: Label = $Margin/Contents/Stats/Popularity

var _hero_id := ""
var _is_unlocked := false
var _profile: ReadabilityProfile


func _ready() -> void:
	super()
	selection_requested.connect(_on_selection_requested)
	_profile = SettingsManager.get_readability_profile()
	_apply_readability_profile()


func present(hero: Dictionary, is_unlocked: bool = true) -> void:
	_hero_id = str(hero.id)
	_is_unlocked = is_unlocked
	title_label.text = str(hero.title)
	description_label.text = (
		str(hero.description)
		if is_unlocked
		else "This hero has not yet joined your legends."
	)
	ability_label.text = str(hero.ability)
	drawback_label.text = str(hero.drawback)
	ability_label.visible = is_unlocked
	drawback_label.visible = is_unlocked
	stats_container.visible = is_unlocked
	unlock_clue_label.text = "Unlock: " + str(hero.unlock_hint)
	unlock_clue_label.visible = !is_unlocked
	gold_label.text = "Gold: " + str(int(hero.starting_stats.gold))
	greed_label.text = "Greed: " + str(int(hero.starting_stats.greed))
	popularity_label.text = "Popularity: " + str(int(hero.starting_stats.popularity))
	if is_unlocked:
		portrait.present(hero)
	else:
		portrait.clear()
	show_front_immediately()
	set_selection_enabled(false)
	await _resize_to_content()


func conceal_until_reveal() -> void:
	front_content.hide()
	card_back.show()


func get_hero_id() -> String:
	return _hero_id


func _on_selection_requested() -> void:
	if _hero_id.is_empty() || !_is_unlocked:
		return
	hero_selected.emit(_hero_id)


func _apply_readability_profile() -> void:
	margin.add_theme_constant_override("margin_left", _profile.content_margin)
	margin.add_theme_constant_override("margin_top", _profile.content_margin)
	margin.add_theme_constant_override("margin_right", _profile.content_margin)
	margin.add_theme_constant_override("margin_bottom", _profile.content_margin)
	contents.add_theme_constant_override("separation", _profile.content_separation)
	_resize_to_content.call_deferred()


func _resize_to_content() -> void:
	if _profile == null || !is_inside_tree():
		return
	await CardContentSizer.resize_to_content(
		self,
		margin,
		description_label,
		_profile.hero_choice_card_width,
		_profile.hero_choice_card_minimum_height
	)


func _get_front_modulate() -> Color:
	return Color.WHITE if _is_unlocked else Color(0.42, 0.42, 0.42, 1.0)
