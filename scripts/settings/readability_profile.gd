class_name ReadabilityProfile
extends RefCounted

var text_scale: float
var event_card_width: float
var event_card_minimum_height: float
var option_card_width: float
var option_card_minimum_height: float
var hero_card_size: Vector2
var hero_choice_card_width: float
var hero_choice_card_minimum_height: float
var traits_panel_width: float
var content_margin: int
var content_separation: int


func _init(
	p_text_scale: float,
	p_event_card_width: float,
	p_event_card_minimum_height: float,
	p_option_card_width: float,
	p_option_card_minimum_height: float,
	p_hero_card_size: Vector2,
	p_hero_choice_card_width: float,
	p_hero_choice_card_minimum_height: float,
	p_traits_panel_width: float,
	p_content_margin: int,
	p_content_separation: int
) -> void:
	text_scale = p_text_scale
	event_card_width = p_event_card_width
	event_card_minimum_height = p_event_card_minimum_height
	option_card_width = p_option_card_width
	option_card_minimum_height = p_option_card_minimum_height
	hero_card_size = p_hero_card_size
	hero_choice_card_width = p_hero_choice_card_width
	hero_choice_card_minimum_height = p_hero_choice_card_minimum_height
	traits_panel_width = p_traits_panel_width
	content_margin = p_content_margin
	content_separation = p_content_separation
