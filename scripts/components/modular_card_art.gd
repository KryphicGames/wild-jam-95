class_name ModularCardArt
extends Control

@export var card_texture: Texture2D
@export_range(1, 256, 1) var source_border := 52
@export_range(1.0, 64.0, 1.0) var minimum_rendered_border := 14.0

const SEAM_OVERLAP := 1.0

var _center: TextureRect
var _top_edge: TextureRect
var _bottom_edge: TextureRect
var _left_edge: TextureRect
var _right_edge: TextureRect
var _top_left: TextureRect
var _top_right: TextureRect
var _bottom_left: TextureRect
var _bottom_right: TextureRect


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_pieces()
	resized.connect(_layout_pieces)
	_layout_pieces()


func _build_pieces() -> void:
	if card_texture == null:
		return
	var texture_size := card_texture.get_size()
	var border := minf(
		float(source_border),
		minf(texture_size.x, texture_size.y) * 0.25
	)
	var center_width := texture_size.x - border * 2.0
	var center_height := texture_size.y - border * 2.0

	_center = _create_piece(
		Rect2(border, border, center_width, center_height),
		TextureRect.STRETCH_KEEP_ASPECT_COVERED
	)
	_top_edge = _create_piece(
		Rect2(border, 0.0, center_width, border),
		TextureRect.STRETCH_SCALE
	)
	_bottom_edge = _create_piece(
		Rect2(border, texture_size.y - border, center_width, border),
		TextureRect.STRETCH_SCALE
	)
	_left_edge = _create_piece(
		Rect2(0.0, border, border, center_height),
		TextureRect.STRETCH_SCALE
	)
	_right_edge = _create_piece(
		Rect2(texture_size.x - border, border, border, center_height),
		TextureRect.STRETCH_SCALE
	)
	_top_left = _create_piece(
		Rect2(0.0, 0.0, border, border),
		TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	)
	_top_right = _create_piece(
		Rect2(texture_size.x - border, 0.0, border, border),
		TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	)
	_bottom_left = _create_piece(
		Rect2(0.0, texture_size.y - border, border, border),
		TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	)
	_bottom_right = _create_piece(
		Rect2(
			texture_size.x - border,
			texture_size.y - border,
			border,
			border
		),
		TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	)


func _create_piece(region: Rect2, stretch_mode: TextureRect.StretchMode) -> TextureRect:
	var atlas_texture := AtlasTexture.new()
	atlas_texture.atlas = card_texture
	atlas_texture.region = region
	atlas_texture.filter_clip = true

	var piece := TextureRect.new()
	piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
	piece.texture = atlas_texture
	piece.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	piece.stretch_mode = stretch_mode
	add_child(piece)
	return piece


func _layout_pieces() -> void:
	if _center == null || card_texture == null:
		return
	var texture_size := card_texture.get_size()
	if texture_size.x <= 0.0 || texture_size.y <= 0.0:
		return
	var uniform_scale := minf(
		size.x / texture_size.x,
		size.y / texture_size.y
	)
	var rendered_border := roundf(clampf(
		float(source_border) * uniform_scale,
		minimum_rendered_border,
		minf(size.x, size.y) * 0.25
	))
	var inner_width := maxf(0.0, size.x - rendered_border * 2.0)
	var inner_height := maxf(0.0, size.y - rendered_border * 2.0)
	var overlapping_inner_rect := Rect2(
		rendered_border - SEAM_OVERLAP,
		rendered_border - SEAM_OVERLAP,
		inner_width + SEAM_OVERLAP * 2.0,
		inner_height + SEAM_OVERLAP * 2.0
	)

	_set_piece_rect(
		_center,
		overlapping_inner_rect
	)
	_set_piece_rect(
		_top_edge,
		Rect2(
			rendered_border - SEAM_OVERLAP,
			0.0,
			inner_width + SEAM_OVERLAP * 2.0,
			rendered_border + SEAM_OVERLAP
		)
	)
	_set_piece_rect(
		_bottom_edge,
		Rect2(
			rendered_border - SEAM_OVERLAP,
			size.y - rendered_border - SEAM_OVERLAP,
			inner_width + SEAM_OVERLAP * 2.0,
			rendered_border + SEAM_OVERLAP
		)
	)
	_set_piece_rect(
		_left_edge,
		Rect2(
			0.0,
			rendered_border - SEAM_OVERLAP,
			rendered_border + SEAM_OVERLAP,
			inner_height + SEAM_OVERLAP * 2.0
		)
	)
	_set_piece_rect(
		_right_edge,
		Rect2(
			size.x - rendered_border - SEAM_OVERLAP,
			rendered_border - SEAM_OVERLAP,
			rendered_border + SEAM_OVERLAP,
			inner_height + SEAM_OVERLAP * 2.0
		)
	)
	_set_piece_rect(
		_top_left,
		Rect2(0.0, 0.0, rendered_border, rendered_border)
	)
	_set_piece_rect(
		_top_right,
		Rect2(
			size.x - rendered_border,
			0.0,
			rendered_border,
			rendered_border
		)
	)
	_set_piece_rect(
		_bottom_left,
		Rect2(
			0.0,
			size.y - rendered_border,
			rendered_border,
			rendered_border
		)
	)
	_set_piece_rect(
		_bottom_right,
		Rect2(
			size.x - rendered_border,
			size.y - rendered_border,
			rendered_border,
			rendered_border
		)
	)


func _set_piece_rect(piece: Control, rect: Rect2) -> void:
	piece.position = rect.position
	piece.size = rect.size
