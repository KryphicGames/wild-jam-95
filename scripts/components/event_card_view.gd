class_name EventCardView
extends AnimatedCardView

@onready var title_label: Label = $Margin/Contents/Title
@onready var margin: MarginContainer = $Margin
@onready var contents: VBoxContainer = $Margin/Contents
@onready var event_image: TextureRect = $Margin/Contents/Image
@onready var description_label: RichTextLabel = $Margin/Contents/Description
@onready var continue_button: Button = $Margin/Contents/Continue


var _profile: ReadabilityProfile


func present(card: Dictionary) -> void:
	description_label.modulate = Color.WHITE
	continue_button.hide()
	title_label.text = str(card.get("title", "Untitled Event"))
	description_label.text = str(card.get("description", ""))
	_set_image(str(card.get("image", "")))
	await _resize_to_content()


func apply_readability_profile(profile: ReadabilityProfile) -> void:
	_profile = profile
	margin.add_theme_constant_override("margin_left", profile.content_margin)
	margin.add_theme_constant_override("margin_top", profile.content_margin)
	margin.add_theme_constant_override("margin_right", profile.content_margin)
	margin.add_theme_constant_override("margin_bottom", profile.content_margin)
	contents.add_theme_constant_override("separation", profile.content_separation)
	_resize_to_content.call_deferred()


func present_choice_result(option: Dictionary) -> void:
	if SettingsManager.settings.reduced_motion:
		description_label.text = _build_result_text(option)
		description_label.modulate = Color.WHITE
		continue_button.show()
		continue_button.grab_focus()
		await continue_button.pressed
		continue_button.hide()
		return

	var fade_out := create_tween()
	fade_out.set_trans(Tween.TRANS_QUAD)
	fade_out.set_ease(Tween.EASE_IN)
	fade_out.tween_property(
		description_label,
		"modulate:a",
		0.0,
		SettingsManager.get_motion_duration(0.16)
	)
	await fade_out.finished

	description_label.text = _build_result_text(option)
	await _resize_to_content()
	var fade_in := create_tween()
	fade_in.set_trans(Tween.TRANS_QUAD)
	fade_in.set_ease(Tween.EASE_OUT)
	fade_in.tween_property(
		description_label,
		"modulate:a",
		1.0,
		SettingsManager.get_motion_duration(0.22)
	)
	await fade_in.finished
	continue_button.show()
	continue_button.grab_focus()
	await continue_button.pressed
	continue_button.hide()


func show_empty_state() -> void:
	continue_button.hide()
	title_label.text = "Journey Complete"
	description_label.text = "No more events are available for this hero."
	event_image.texture = null
	event_image.hide()
	await _resize_to_content()
	show_front_immediately()


func _resize_to_content() -> void:
	if _profile == null || !is_inside_tree():
		return
	await CardContentSizer.resize_to_content(
		self,
		margin,
		description_label,
		_profile.event_card_width,
		_profile.event_card_minimum_height
	)


func _set_image(image_path: String) -> void:
	if image_path.is_empty():
		event_image.texture = null
		event_image.hide()
		return

	var loaded_texture := load(image_path) as Texture2D
	if loaded_texture == null:
		event_image.texture = null
		event_image.hide()
		return

	event_image.texture = loaded_texture
	event_image.show()


func _build_result_text(option: Dictionary) -> String:
	var authored_result := str(option.get("result", ""))
	var result_text := authored_result
	if result_text.is_empty():
		var reactions: Array[String] = []
		var effects: Dictionary = option.get("effects", {})
		var gold_change := int(effects.get("gold", 0))
		var greed_change := int(effects.get("greed", 0))
		var popularity_change := int(effects.get("popularity", 0))

		if gold_change > 0:
			reactions.append("Your purse grows noticeably heavier.")
		elif gold_change < 0:
			reactions.append("Your purse feels lighter once the matter is settled.")
		if greed_change > 0:
			reactions.append("Ambition tightens its hold on your legend.")
		elif greed_change < 0:
			reactions.append("The pull of greed loosens within you.")
		if popularity_change > 0:
			reactions.append("Word of the deed begins spreading in your favor.")
		elif popularity_change < 0:
			reactions.append("The story spreads, and not everyone tells it kindly.")

		result_text = (
			"The decision is made, and the road ahead subtly changes with it."
			if reactions.is_empty()
			else " ".join(reactions)
		)

	var relic_unlock_text := str(option.get("relic_unlock_text", ""))
	if !relic_unlock_text.is_empty():
		result_text += "\n\n" + relic_unlock_text
	var hero_unlock_text := str(option.get("hero_unlock_text", ""))
	if !hero_unlock_text.is_empty():
		result_text += "\n\n" + hero_unlock_text
	return result_text
