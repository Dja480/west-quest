class_name CrossroadsEnemy
extends CharacterBody2D

const COMBAT_SPARK_SCRIPT := preload("res://scripts/combat/combat_spark.gd")

signal defeated(enemy: CrossroadsEnemy)

enum EnemyState { PATROL, CHASE, ATTACK, RETREAT }

@export var enemy_id := "enemy"
@export var display_name := "Enemy"
@export var max_health := 30
@export var armour := 0
@export var move_speed := 72.0
@export var contact_damage := 8
@export var attack_range := 44.0
@export var aggro_range := 240.0
@export var loot_value := 5
@export var sprite_sheet: Texture2D
@export var frame_size := Vector2i(128, 128)
@export var sprite_scale := Vector2(0.62, 0.62)
## Physical body collision stays around the feet, while combat targeting is
## centred in the visible sprite so shots aimed at the head can still connect.
@export var body_radius := 30.0
@export var hit_radius := 44.0
@export var hit_target_offset := Vector2(0.0, -28.0)
@export var is_training_dummy := false
@export var is_debug_boss := false

var current_health := 0
var _attack_cooldown := 0.0
var _hurt_time := 0.0
var _knockback := Vector2.ZERO
var _dead := false
var _sprite: AnimatedSprite2D
var _home_position := Vector2.ZERO
var _patrol_time := 0.0
var _attack_pulse := 0.0
var _state := EnemyState.PATROL


func _ready() -> void:
	current_health = max_health
	_home_position = global_position
	attack_range = maxf(attack_range, hit_radius + 20.0)
	add_to_group("enemies")
	_create_collision()
	_create_visual()
	queue_redraw()


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_attack_cooldown = maxf(_attack_cooldown - delta, 0.0)
	_hurt_time = maxf(_hurt_time - delta, 0.0)
	_attack_pulse = maxf(_attack_pulse - delta, 0.0)
	if _sprite != null:
		_sprite.modulate = Color.WHITE if _hurt_time <= 0.0 else Color("ffb5a4")
		_sprite.scale = sprite_scale * (1.08 if _attack_pulse > 0.0 else 1.0)

	var player := get_tree().get_first_node_in_group("player") as KingdomPlayerController
	if player == null or is_training_dummy:
		velocity = _knockback
		_knockback = _knockback.move_toward(Vector2.ZERO, 900.0 * delta)
		move_and_slide()
		return

	var to_player := player.global_position - global_position
	var distance := to_player.length()
	var desired_velocity := _get_patrol_velocity(delta)
	if distance < aggro_range:
		if distance <= attack_range:
			_state = EnemyState.ATTACK
			desired_velocity = Vector2.ZERO
			if _attack_cooldown <= 0.0:
				_attack_cooldown = 1.05 if is_debug_boss else 1.35
				_attack_pulse = 0.16
				_deal_contact_hit(player, to_player)
		else:
			desired_velocity = _get_combat_velocity(to_player, distance)

	velocity = desired_velocity + _knockback
	_knockback = _knockback.move_toward(Vector2.ZERO, 900.0 * delta)
	move_and_slide()
	if _sprite != null:
		_sprite.flip_h = velocity.x < -3.0
		_sprite.play("walk" if velocity.length() > 8.0 else "idle")
	queue_redraw()


func _get_patrol_velocity(delta: float) -> Vector2:
	_state = EnemyState.PATROL
	_patrol_time += delta
	if is_training_dummy:
		return Vector2.ZERO
	var patrol_radius := 18.0 if enemy_id.begins_with("skink") else 10.0
	if is_debug_boss:
		patrol_radius = 6.0
	var phase := _patrol_time * (1.4 if enemy_id.begins_with("skink") else 0.8) + float(get_instance_id() % 11)
	var target := _home_position + Vector2(cos(phase), sin(phase * 0.7)) * patrol_radius
	return (target - global_position).limit_length(move_speed * 0.45)


func _get_combat_velocity(to_player: Vector2, distance: float) -> Vector2:
	var toward := to_player.normalized()
	if enemy_id.begins_with("skink"):
		var preferred_range := 92.0
		var strafe := Vector2(-toward.y, toward.x) * sin(_patrol_time * 4.0 + float(get_instance_id() % 7))
		if distance < preferred_range:
			_state = EnemyState.RETREAT
			return (-toward * 0.8 + strafe * 0.55).normalized() * move_speed
		_state = EnemyState.CHASE
		return (toward * 0.82 + strafe * 0.38).normalized() * move_speed
	_state = EnemyState.CHASE
	return toward * move_speed


func _deal_contact_hit(player: KingdomPlayerController, to_player: Vector2) -> void:
	if player.has_method("receive_enemy_hit"):
		player.receive_enemy_hit(contact_damage, to_player.normalized())
		return
	var stats := player.get_node_or_null("Stats") as PlayerStats
	if stats != null:
		stats.take_damage(contact_damage)
		player.global_position += to_player.normalized() * 7.0
		CombatText.spawn(get_parent(), player.global_position + Vector2(0.0, -62.0), "-%d" % contact_damage, Color("ff8c80"))


func take_hit(amount: int, hit_direction: Vector2, knockback_strength: float = 180.0, armour_break: int = 0) -> void:
	if _dead:
		return
	if armour_break > 0:
		armour = maxi(armour - armour_break, 0)
	var actual_damage := maxi(amount - armour, 1)
	current_health = maxi(current_health - actual_damage, 0)
	_hurt_time = 0.12
	_knockback = hit_direction.normalized() * knockback_strength
	COMBAT_SPARK_SCRIPT.spawn(get_parent(), global_position + Vector2(0.0, -18.0), Color("fff0ad"))
	CombatText.spawn(get_parent(), global_position + Vector2(0.0, -48.0), str(actual_damage), Color("fff0c2"))
	if current_health <= 0:
		_die()
	queue_redraw()


func _die() -> void:
	_dead = true
	remove_from_group("enemies")
	if _sprite != null:
		_sprite.modulate = Color(0.35, 0.35, 0.35, 0.7)
		_sprite.stop()
	LootDrop.spawn(get_parent(), global_position, loot_value)
	defeated.emit(self)
	queue_free()


func _create_collision() -> void:
	var collision := CollisionShape2D.new()
	collision.name = "BodyHitbox"
	var shape := CircleShape2D.new()
	shape.radius = body_radius
	collision.shape = shape
	collision.position = Vector2(0.0, 18.0)
	add_child(collision)


func get_combat_hit_center() -> Vector2:
	return global_position + hit_target_offset


func _create_visual() -> void:
	if sprite_sheet == null:
		return
	var frames := SpriteFrames.new()
	frames.add_animation("idle")
	frames.set_animation_speed("idle", 3.0 if not is_debug_boss else 2.0)
	frames.set_animation_loop("idle", true)
	frames.add_animation("walk")
	frames.set_animation_speed("walk", 7.0 if not is_debug_boss else 4.0)
	frames.set_animation_loop("walk", true)
	for frame_index in 4:
		var atlas := AtlasTexture.new()
		atlas.atlas = sprite_sheet
		atlas.region = Rect2(frame_index * frame_size.x, 0, frame_size.x, frame_size.y)
		frames.add_frame("walk", atlas)
		frames.add_frame("idle", atlas)

	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = frames
	_sprite.animation = "idle"
	_sprite.scale = sprite_scale
	_sprite.position = Vector2(0.0, -24.0 if not is_debug_boss else -38.0)
	_sprite.play()
	add_child(_sprite)


func _draw() -> void:
	var bar_width := 42.0 if not is_debug_boss else 64.0
	var y := -68.0 if not is_debug_boss else -102.0
	if not is_training_dummy:
		draw_rect(Rect2(-bar_width * 0.5, y, bar_width, 6.0), Color("2a1616"))
		draw_rect(Rect2(-bar_width * 0.5 + 1.0, y + 1.0, (bar_width - 2.0) * float(current_health) / float(max_health), 4.0), Color("dc3e38"))
	else:
		draw_rect(Rect2(-12.0, -48.0, 24.0, 52.0), Color("7a4c28"))
		draw_circle(Vector2(0.0, -54.0), 18.0, Color("d4b07a"))
		draw_line(Vector2(-26.0, 22.0), Vector2(26.0, 22.0), Color("5b3521"), 5.0)
