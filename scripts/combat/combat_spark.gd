class_name CombatSpark
extends Node2D

enum SparkKind { HIT, DUST, SMOKE }

var spark_kind := SparkKind.HIT
var tint := Color("fff0b5")
var lifetime := 0.22
var _time_left := 0.0


static func spawn(parent: Node, world_position: Vector2, colour: Color, kind := SparkKind.HIT) -> void:
	var spark = load("res://scripts/combat/combat_spark.gd").new()
	spark.global_position = world_position
	spark.tint = colour
	spark.spark_kind = kind
	parent.add_child(spark)


func _ready() -> void:
	_time_left = lifetime if spark_kind == SparkKind.HIT else 0.34
	queue_redraw()


func _process(delta: float) -> void:
	_time_left -= delta
	if spark_kind == SparkKind.DUST:
		position += Vector2(-8.0, -14.0) * delta
	elif spark_kind == SparkKind.SMOKE:
		position += Vector2(-4.0, -22.0) * delta
	queue_redraw()
	if _time_left <= 0.0:
		queue_free()


func _draw() -> void:
	var progress := clampf(_time_left / maxf(lifetime if spark_kind == SparkKind.HIT else 0.34, 0.01), 0.0, 1.0)
	var colour := Color(tint, progress)
	match spark_kind:
		SparkKind.HIT:
			for angle in [0.2, 1.4, 2.6, 3.8, 5.0]:
				var direction := Vector2.RIGHT.rotated(angle)
				draw_line(direction * 4.0, direction * (13.0 - progress * 4.0), colour, 2.0)
		SparkKind.DUST:
			draw_circle(Vector2(-5.0, 2.0), 8.0, Color(colour, progress * 0.35))
			draw_circle(Vector2(5.0, -1.0), 5.0, Color(colour, progress * 0.22))
		SparkKind.SMOKE:
			draw_circle(Vector2.ZERO, 9.0, Color(colour, progress * 0.30))
			draw_circle(Vector2(6.0, -6.0), 6.0, Color(colour, progress * 0.20))
