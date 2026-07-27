class_name CardContentSizer
extends RefCounted


static func resize_to_content(
	card: Control,
	margin: MarginContainer,
	description: RichTextLabel,
	width: float,
	minimum_height: float
) -> void:
	description.custom_minimum_size = Vector2.ZERO
	card.custom_minimum_size = Vector2(width, minimum_height)
	card.size = Vector2(width, minimum_height)
	await card.get_tree().process_frame
	description.custom_minimum_size.y = ceilf(description.get_content_height())
	await card.get_tree().process_frame

	var required_height := maxf(
		minimum_height,
		margin.get_combined_minimum_size().y
	)
	card.custom_minimum_size = Vector2(width, required_height)
	card.size = Vector2(width, required_height)
