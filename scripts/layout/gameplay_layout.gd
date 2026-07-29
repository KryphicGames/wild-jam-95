class_name GameplayLayout
extends Control

const BOARD_SIZE := Vector2(1600, 900)
const BOARD_PADDING := 24.0
const COLUMN_GAP := 28.0
const SECTION_GAP := 28.0
const OPTION_GAP := 24.0
const OPTION_HOVER_CLEARANCE := 20.0
const OPTION_BOTTOM_CLEARANCE := 18.0
const RELIC_PANEL_HEIGHT := 158.0
const SIDEBAR_PANEL_GAP := 18.0

@onready var hero_card: HeroCardView = $HeroCard
@onready var event_card: EventCardView = $EventCard
@onready var options_viewport: ScrollContainer = $OptionsViewport
@onready var options_content: Control = $OptionsViewport/OptionsContent
@onready var option_cards: Array[OptionCardView] = [
	$OptionsViewport/OptionsContent/LeftOption as OptionCardView,
	$OptionsViewport/OptionsContent/MiddleOption as OptionCardView,
	$OptionsViewport/OptionsContent/RightOption as OptionCardView
]
@onready var legend_traits: LegendTraitsView = $LegendTraits
@onready var relic_panel = $RelicPanel
@onready var deal_hint: Label = $DealHint
@onready var draw_pile: Control = $DrawPile

var _layout_queued := false


func _ready() -> void:
	SettingsManager.settings_changed.connect(_on_settings_changed)
	event_card.resized.connect(_queue_layout)
	for option_card in option_cards:
		option_card.resized.connect(_queue_layout)
	apply_readability_profile()


func apply_readability_profile() -> void:
	var profile := SettingsManager.get_readability_profile()
	event_card.apply_readability_profile(profile)
	for option_card in option_cards:
		option_card.apply_readability_profile(profile)
	hero_card.apply_readability_profile(profile)
	legend_traits.apply_readability_profile(profile)
	relic_panel.apply_readability_profile(profile)
	hero_card.custom_minimum_size = profile.hero_card_size
	hero_card.size = profile.hero_card_size
	legend_traits.custom_minimum_size.x = profile.traits_panel_width
	relic_panel.custom_minimum_size.x = profile.traits_panel_width
	refresh_layout()


func refresh_layout() -> void:
	_layout_queued = false
	var profile := SettingsManager.get_readability_profile()
	var sidebar_width := maxf(
		profile.hero_card_size.x,
		profile.traits_panel_width
	)
	var main_left := BOARD_PADDING + sidebar_width + COLUMN_GAP
	var main_width := BOARD_SIZE.x - main_left - BOARD_PADDING

	hero_card.position = Vector2(
		BOARD_PADDING + (sidebar_width - hero_card.size.x) * 0.5,
		BOARD_PADDING
	)
	relic_panel.position = Vector2(
		BOARD_PADDING + (sidebar_width - profile.traits_panel_width) * 0.5,
		hero_card.position.y + hero_card.size.y + SECTION_GAP
	)
	relic_panel.size = Vector2(profile.traits_panel_width, RELIC_PANEL_HEIGHT)
	legend_traits.position = Vector2(
		relic_panel.position.x,
		relic_panel.position.y + relic_panel.size.y + SIDEBAR_PANEL_GAP
	)
	legend_traits.size = Vector2(
		profile.traits_panel_width,
		BOARD_SIZE.y - legend_traits.position.y - BOARD_PADDING
	)

	event_card.position = Vector2(
		main_left + (main_width - event_card.size.x) * 0.5,
		BOARD_PADDING
	)

	var options_width := (
		profile.option_card_width * option_cards.size()
		+ OPTION_GAP * (option_cards.size() - 1)
	)
	var options_top: float = relic_panel.position.y - OPTION_HOVER_CLEARANCE
	var options_height := maxf(
		0.0,
		BOARD_SIZE.y - options_top - OPTION_BOTTOM_CLEARANCE
	)
	options_viewport.position = Vector2(
		main_left + (main_width - options_width) * 0.5,
		options_top
	)
	options_viewport.size = Vector2(options_width, options_height)

	var tallest_option := profile.option_card_minimum_height
	for index in range(option_cards.size()):
		var option_card := option_cards[index]
		option_card.position = Vector2(
			index * (profile.option_card_width + OPTION_GAP),
			OPTION_HOVER_CLEARANCE
		)
		tallest_option = maxf(tallest_option, option_card.size.y)
	var content_height := tallest_option + OPTION_HOVER_CLEARANCE
	options_content.custom_minimum_size = Vector2(options_width, content_height)
	options_content.size = Vector2(options_width, content_height)

	deal_hint.position = Vector2(main_left, BOARD_SIZE.y - 30.0)
	deal_hint.size = Vector2(main_width, 24.0)
	draw_pile.position = Vector2(BOARD_SIZE.x - BOARD_PADDING, options_top)


func get_event_draw_origin() -> Vector2:
	return (
		event_card.get_parent().get_global_transform().affine_inverse()
		* draw_pile.global_position
	)


func get_option_draw_origin() -> Vector2:
	return (
		options_content.get_global_transform().affine_inverse()
		* draw_pile.global_position
	)


func _on_settings_changed() -> void:
	apply_readability_profile()


func _queue_layout() -> void:
	if _layout_queued:
		return
	_layout_queued = true
	refresh_layout.call_deferred()
