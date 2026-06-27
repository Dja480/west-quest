class_name QuestArrow
extends Node2D

var target: Node2D
var tint := Color("ffd25b")


func _ready() -> void:
	z_index = 20
	queue_redraw()


func _process(_delta: float) -> void:
	if target == null or not is_instance_valid(target):
		visible = false
		return
	visible = true
	global_position = target.global_position + Vector2(0.0, -78.0 + sin(Time.get_ticks_msec() * 0.008) * 7.0)
	queue_redraw()


func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(0.0, 20.0), Vector2(-15.0, -7.0), Vector2(15.0, -7.0)]), Color(tint, 0.94))
	draw_polyline(PackedVector2Array([Vector2(0.0, 20.0), Vector2(-15.0, -7.0), Vector2(15.0, -7.0), Vector2(0.0, 20.0)]), Color("51350c"), 3.0)
