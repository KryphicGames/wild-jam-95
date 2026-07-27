class_name LegendTraitsView
extends Control

const LEGEND_TRAIT_CATALOG := preload("res://scripts/traits/legend_trait_catalog.gd")

@onready var traits_label: RichTextLabel = $Margin/Layout/Traits
@onready var relics_label: RichTextLabel = $Margin/Layout/Relics
@onready var margin: MarginContainer = $Margin
@onready var layout: VBoxContainer = $Margin/Layout

var _catalog = LEGEND_TRAIT_CATALOG.new()


func present(flags: Array, active_relics: Array[Dictionary] = []) -> void:
	var relic_lines: Array[String] = []
	for relic in active_relics:
		var bonus_label := " [Bonus]" if bool(relic.get("is_bonus", false)) else ""
		var spent_label := " [Spent]" if bool(relic.get("is_spent", false)) else ""
		relic_lines.append(
			"[b]" + str(relic.title) + bonus_label + spent_label + "[/b]"
		)
	if relic_lines.is_empty():
		relics_label.text = "[b]Relics[/b]\nNone carried"
	else:
		relics_label.text = "[b]Relics[/b]\n" + "\n".join(relic_lines)
	var formatted_traits := _catalog.format_traits(flags)
	if formatted_traits.is_empty():
		traits_label.text = "Your important decisions will leave their mark here."
	else:
		traits_label.text = formatted_traits


func apply_readability_profile(profile: ReadabilityProfile) -> void:
	margin.add_theme_constant_override("margin_left", profile.content_margin)
	margin.add_theme_constant_override("margin_top", profile.content_margin)
	margin.add_theme_constant_override("margin_right", profile.content_margin)
	margin.add_theme_constant_override("margin_bottom", profile.content_margin)
	layout.add_theme_constant_override("separation", profile.content_separation)
