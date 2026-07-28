class_name HeroCardView
extends TextureRect

@onready var portrait: HeroPortraitView = $Margin/Contents/Portrait
@onready var margin: MarginContainer = $Margin
@onready var contents: VBoxContainer = $Margin/Contents
@onready var title_label: Label = $Margin/Contents/Title
@onready var journey_label: Label = $Margin/Contents/Journey
@onready var gold_label: Label = $Margin/Contents/Stats/Gold
@onready var greed_label: Label = $Margin/Contents/Stats/Greed
@onready var popularity_label: Label = $Margin/Contents/Stats/Popularity


func present(hero: Dictionary, gold: int, greed: int, popularity: int) -> void:
	title_label.text = str(hero.get("title", "Hero"))
	portrait.present(hero)
	refresh_stats(gold, greed, popularity)


func refresh_stats(gold: int, greed: int, popularity: int) -> void:
	gold_label.text = "Gold: " + str(gold)
	greed_label.text = "Greed: " + str(greed)
	popularity_label.text = "Popularity: " + str(popularity)


func refresh_journey(journey_text: String) -> void:
	journey_label.text = journey_text


func apply_readability_profile(profile: ReadabilityProfile) -> void:
	margin.add_theme_constant_override("margin_left", profile.content_margin)
	margin.add_theme_constant_override("margin_top", profile.content_margin)
	margin.add_theme_constant_override("margin_right", profile.content_margin)
	margin.add_theme_constant_override("margin_bottom", profile.content_margin)
	contents.add_theme_constant_override("separation", profile.content_separation)
