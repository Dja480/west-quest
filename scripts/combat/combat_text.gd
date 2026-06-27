class_name CombatText
extends Node2D

var message := "0"
var tint := Color.WHITE
var lifetime := 0.65
var _time_left := 0.65


static func spawn(parent: Node, world_position: Vector2, text: String, colour: Color) -> void:
	var floating_text := CombatText.new()
	floating_text.global_position = world_position
	floating_text.message = text
	floating_text.tint = colour
	parent.add_child(floating_text)


func _ready() -> void:
	queue_redraw()


func _process(delta: float) -> void:
	_time_left -= delta
	global_position += Vector2(0.0, -38.0) * delta
	queue_redraw()
	if _time_left <= 0.0:
		queue_free()


func _draw() -> void:
	var alpha := clampf(_time_left / lifetime, 0.0, 1.0)
	var font := ThemeDB.fallback_font
	var font_size := 22
	var size := font.get_string_size(message, HORIZONTAL_ALIGNMENT_CENTER, -1.0, font_size)
	draw_string(font, Vector2(-size.x * 0.5 + 1.0, 1.0), message, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, Color(0.05, 0.04, 0.03, alpha))
	draw_string(font, Vector2(-size.x * 0.5, 0.0), message, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, Color(tint, alpha))
