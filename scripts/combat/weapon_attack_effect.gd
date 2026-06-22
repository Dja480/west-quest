class_name WeaponAttackEffect
extends Node2D

enum EffectKind { MELEE, PROJECTILE }

var effect_kind := EffectKind.MELEE
var direction := Vector2.RIGHT
var tint := Color("f4c06c")
var reach := 72.0
var projectile_speed := 600.0
var lifetime := 0.24
var _time_left := 0.0


func _ready() -> void:
	_time_left = lifetime
	rotation = direction.angle()
	queue_redraw()


func _process(delta: float) -> void:
	_time_left -= delta
	if effect_kind == EffectKind.PROJECTILE:
		global_position += direction * projectile_speed * delta
	queue_redraw()
	if _time_left <= 0.0:
		queue_free()


func _draw() -> void:
	var alpha := clampf(_time_left / maxf(lifetime, 0.01), 0.0, 1.0)
	var colour := Color(tint, alpha)
	if effect_kind == EffectKind.PROJECTILE:
		draw_circle(Vector2.ZERO, 7.0, colour)
		draw_circle(Vector2.ZERO, 3.0, Color(1.0, 0.94, 0.72, alpha))
		return

	draw_arc(Vector2.ZERO, reach, -0.78, 0.78, 18, colour, 6.0)
