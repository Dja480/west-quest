extends Node2D

enum EffectKind { MELEE, PROJECTILE }

var effect_kind := EffectKind.MELEE
var attack_style := ItemData.AttackStyle.LIGHT_MELEE
var direction := Vector2.RIGHT
var tint := Color("f4c06c")
var damage := 5
var reach := 72.0
var projectile_speed := 600.0
var knockback_strength := 170.0
var armour_break := 0
var remaining_hits := 1
var splash_radius := 0.0
var _impact_left := 0.12
var _lifetime := 0.28
var _hit_enemies: Array[CrossroadsEnemy] = []


func _ready() -> void:
	rotation = direction.angle()
	if effect_kind == EffectKind.PROJECTILE:
		_lifetime = maxf(reach / maxf(projectile_speed, 1.0) + _impact_left, 0.34)
	queue_redraw()


func _process(delta: float) -> void:
	_impact_left -= delta
	_lifetime -= delta
	if _impact_left <= 0.0:
		if effect_kind == EffectKind.MELEE:
			_apply_melee_hit()
			queue_free()
			return
		global_position += direction * projectile_speed * delta
		_apply_projectile_hits()
	queue_redraw()
	if _lifetime <= 0.0:
		queue_free()


func _apply_melee_hit() -> void:
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as CrossroadsEnemy
		if enemy == null or enemy in _hit_enemies:
			continue
		var offset := enemy.get_combat_hit_center() - global_position
		var distance := offset.length()
		if distance <= reach + enemy.hit_radius and (distance <= 1.0 or direction.dot(offset.normalized()) >= 0.10):
			_hit_enemy(enemy)


func _apply_projectile_hits() -> void:
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as CrossroadsEnemy
		if enemy == null or enemy in _hit_enemies:
			continue
		if enemy.get_combat_hit_center().distance_to(global_position) <= 32.0 + enemy.hit_radius:
			_hit_enemy(enemy)
			if remaining_hits <= 0:
				queue_free()
				return


func _hit_enemy(enemy: CrossroadsEnemy) -> void:
	_hit_enemies.append(enemy)
	enemy.take_hit(damage, direction, knockback_strength, armour_break)
	if splash_radius > 0.0:
		for node in get_tree().get_nodes_in_group("enemies"):
			var nearby := node as CrossroadsEnemy
			if nearby == null or nearby == enemy or nearby in _hit_enemies:
				continue
			if nearby.global_position.distance_to(enemy.global_position) <= splash_radius:
				_hit_enemies.append(nearby)
				nearby.take_hit(maxi(roundi(damage * 0.65), 1), (nearby.global_position - enemy.global_position).normalized(), knockback_strength * 0.7)
	remaining_hits -= 1


func _draw() -> void:
	var alpha := clampf(_lifetime / 0.40, 0.0, 1.0)
	var colour := Color(tint, alpha)
	if effect_kind == EffectKind.MELEE:
		draw_arc(Vector2.ZERO, reach, -0.78, 0.78, 18, colour, 5.0)
		return
	match attack_style:
		ItemData.AttackStyle.ARROW:
			draw_line(Vector2(-20.0, 0.0), Vector2(8.0, 0.0), colour, 3.0)
			draw_colored_polygon(PackedVector2Array([Vector2(13.0, 0.0), Vector2(4.0, -5.0), Vector2(4.0, 5.0)]), colour)
		ItemData.AttackStyle.POWDER_SHOT:
			draw_circle(Vector2(-7.0, 1.0), 9.0, Color(colour, alpha * 0.35))
			draw_circle(Vector2.ZERO, 9.0, colour)
		_:
			draw_circle(Vector2.ZERO, 9.0, colour)
			draw_arc(Vector2.ZERO, 15.0, 0.0, TAU, 12, Color("fff0bd", alpha), 2.0)
