class_name RelicPanelView
extends Control

@onready var margin: MarginContainer = $Margin
@onready var layout: VBoxContainer = $Margin/Layout
@onready var slots: Array = [
	$Margin/Layout/Slots/First,
	$Margin/Layout/Slots/Second,
	$Margin/Layout/Slots/Third
]


func present(active_relics: Array[Dictionary]) -> void:
	for index in range(slots.size()):
		slots[index].present(active_relics[index] if index < active_relics.size() else {})


func apply_readability_profile(profile: ReadabilityProfile) -> void:
	var panel_margin := maxi(12, int(profile.content_margin * 0.55))
	margin.add_theme_constant_override("margin_left", panel_margin)
	margin.add_theme_constant_override("margin_top", panel_margin)
	margin.add_theme_constant_override("margin_right", panel_margin)
	margin.add_theme_constant_override("margin_bottom", panel_margin)
	layout.add_theme_constant_override("separation", maxi(6, int(profile.content_separation * 0.75)))
