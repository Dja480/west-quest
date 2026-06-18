class_name SlantedBar
extends Control

@export var current_value: float = 1.0:
	set(value):
		current_value = value
		queue_redraw()
@export var max_value: float = 1.0:
	set(value):
		max_value = value
		queue_redraw()
@export var fill_color: Color = Color(0.95, 0.14, 0.14, 1.0):
	set(value):
		fill_color = value
		queue_redraw()
@export var background_color: Color = Color(0.12, 0.05, 0.05, 0.86):
	set(value):
		background_color = value
		queue_redraw()
@export var border_color: Color = Color(0.06, 0.03, 0.02, 1.0):
	set(value):
		border_color = value
		queue_redraw()
@export var edge_slant_width: float = 34.0:
	set(value):
		edge_slant_width = value
		queue_redraw()
@export var border_width: float = 2.0:
	set(value):
		border_width = value
		queue_redraw()


func set_values(new_current_value: float, new_max_value: float) -> void:
	current_value = new_current_value
	max_value = maxf(new_max_value, 0.0)
	queue_redraw()


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return

	var background_points := _shape_points(size.x, edge_slant_width)
	draw_colored_polygon(background_points, background_color)

	var ratio := 0.0
	if max_value > 0.0:
		ratio = clampf(current_value / max_value, 0.0, 1.0)

	if ratio > 0.0:
		var fill_width := size.x * ratio
		draw_colored_polygon(_shape_points(fill_width, mini(edge_slant_width, fill_width)), fill_color)

	var outline_points := background_points.duplicate()
	outline_points.append(background_points[0])
	draw_polyline(outline_points, border_color, border_width)


func _shape_points(width: float, slant_width: float) -> PackedVector2Array:
	var clamped_width := maxf(width, 0.0)
	var clamped_slant := clampf(slant_width, 0.0, clamped_width)

	if clamped_slant == 0.0:
		return PackedVector2Array([
			Vector2.ZERO,
			Vector2(clamped_width, 0.0),
			Vector2(clamped_width, size.y),
			Vector2(0.0, size.y),
		])

	return PackedVector2Array([
		Vector2.ZERO,
		Vector2(clamped_width, 0.0),
		Vector2(clamped_width - clamped_slant, size.y),
		Vector2(0.0, size.y),
	])
