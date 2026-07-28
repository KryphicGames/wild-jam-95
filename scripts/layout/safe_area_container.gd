class_name SafeAreaContainer
extends MarginContainer

const DESKTOP_MARGINS := Vector4(40, 30, 40, 30)


func _ready() -> void:
	get_tree().root.size_changed.connect(_update_margins)
	_update_margins.call_deferred()


func _update_margins() -> void:
	var margins := DESKTOP_MARGINS
	if OS.get_name() == "Android" || OS.get_name() == "iOS":
		margins = _get_mobile_safe_margins()
	add_theme_constant_override("margin_left", roundi(margins.x))
	add_theme_constant_override("margin_top", roundi(margins.y))
	add_theme_constant_override("margin_right", roundi(margins.z))
	add_theme_constant_override("margin_bottom", roundi(margins.w))


func _get_mobile_safe_margins() -> Vector4:
	var window_size := DisplayServer.window_get_size()
	if window_size.x <= 0 || window_size.y <= 0:
		return DESKTOP_MARGINS

	var safe_area := DisplayServer.get_display_safe_area()
	if safe_area.size.x <= 0 || safe_area.size.y <= 0:
		return DESKTOP_MARGINS

	var viewport_size := get_viewport_rect().size
	var coordinate_scale := Vector2(
		viewport_size.x / float(window_size.x),
		viewport_size.y / float(window_size.y)
	)
	var safe_left := maxf(0.0, float(safe_area.position.x))
	var safe_top := maxf(0.0, float(safe_area.position.y))
	var safe_right := maxf(
		0.0,
		float(window_size.x - safe_area.end.x)
	)
	var safe_bottom := maxf(
		0.0,
		float(window_size.y - safe_area.end.y)
	)
	return Vector4(
		maxf(DESKTOP_MARGINS.x, safe_left * coordinate_scale.x),
		maxf(DESKTOP_MARGINS.y, safe_top * coordinate_scale.y),
		maxf(DESKTOP_MARGINS.z, safe_right * coordinate_scale.x),
		maxf(DESKTOP_MARGINS.w, safe_bottom * coordinate_scale.y)
	)
