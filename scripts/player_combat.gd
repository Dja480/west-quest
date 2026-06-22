class_name KingdomPlayerController
extends CharacterBody2D

signal facing_changed(sprite_direction: SpriteDirection)
signal attack_started(weapon: ItemData, direction: Vector2)

enum SpriteDirection {
	TOP_LEFT,
	TOP_RIGHT,
	BOTTOM_LEFT,
	BOTTOM_RIGHT,
}

# The rows in the cleaned atlas are top-left, top-right, bottom-left, bottom-right.
const FRAME_SIZE := Vector2i(192, 320)
const RUN_FRAME_COLUMNS := [0, 1, 2, 3]
const ROLL_FRAME_COLUMNS := [4, 5, 6, 5]
const ATTACK_FRAME_COLUMNS := [7, 8, 9, 10]
const ATTACK_EFFECT_SCRIPT := preload("res://scripts/combat/weapon_attack_effect.gd")

@export var move_speed := 260.0
@export var walk_frames_per_second := 12.0
@export var roll_speed := 520.0
@export var roll_duration := 0.42
@export var roll_stamina_cost := 15
@export var stamina_regen_delay := 2.5
@export var stamina_regen_per_second := 35.0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _stats := get_node_or_null("Stats") as PlayerStats
@onready var _inventory := get_node_or_null("Inventory") as PlayerInventory

var move_input := Vector2.ZERO
var sprite_direction := SpriteDirection.BOTTOM_RIGHT

# Each axis is remembered independently, so up-left -> right -> down becomes
# top-right -> bottom-right instead of choosing a random cardinal frame.
var _facing_axis := Vector2i(1, 1)
var _last_movement_direction := Vector2(1.0, 1.0).normalized()
var _walk_frame_index := 0
var _walk_frame_timer := 0.0
var _base_sprite_scale := Vector2.ONE
var _is_rolling := false
var _roll_direction := Vector2.ZERO
var _roll_time_left := 0.0
var _roll_elapsed := 0.0
var _is_attacking := false
var _attack_direction := Vector2(1.0, 1.0).normalized()
var _attack_time_left := 0.0
var _attack_elapsed := 0.0
var _active_attack_duration := 0.34
var _active_attack_move_multiplier := 0.30
var _active_weapon: ItemData
var _attack_effect_spawned := false
var _stamina_regen_delay_left := 0.0
var _stamina_regen_accumulator := 0.0


func _ready() -> void:
	_base_sprite_scale = _sprite.scale
	_sprite.region_enabled = true
	if _inventory != null:
		_inventory.equipment_changed.connect(_refresh_attack_profile)
	_refresh_attack_profile()
	_apply_animation_frame(_get_idle_frame())


func _physics_process(delta: float) -> void:
	move_input = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if move_input != Vector2.ZERO:
		_last_movement_direction = move_input.normalized()

	# Rolling takes priority and always interrupts a slow attack.
	if Input.is_action_just_pressed("dodge"):
		_try_start_roll()
	elif Input.is_action_just_pressed("attack"):
		_try_start_attack()

	if _is_rolling:
		_update_roll(delta)
	elif _is_attacking:
		_update_attack(delta)
	else:
		velocity = move_input * _get_current_move_speed()
		if move_input != Vector2.ZERO:
			_update_sprite_direction(move_input)
			_update_walk_animation(delta)
		else:
			_reset_walk_animation()

	move_and_slide()
	_update_stamina_regen(delta)


func _update_sprite_direction(input_direction: Vector2) -> void:
	if input_direction.x < 0.0:
		_facing_axis.x = -1
	elif input_direction.x > 0.0:
		_facing_axis.x = 1
	if input_direction.y < 0.0:
		_facing_axis.y = -1
	elif input_direction.y > 0.0:
		_facing_axis.y = 1

	var next_direction := _direction_from_axes()
	if next_direction == sprite_direction:
		return
	sprite_direction = next_direction
	_walk_frame_index = 0
	_walk_frame_timer = 0.0
	facing_changed.emit(sprite_direction)


func _update_walk_animation(delta: float) -> void:
	_walk_frame_timer += delta
	var speed_ratio := clampf(_get_current_move_speed() / maxf(move_speed, 1.0), 0.55, 1.55)
	var frame_duration := 1.0 / maxf(walk_frames_per_second * speed_ratio, 1.0)
	while _walk_frame_timer >= frame_duration:
		_walk_frame_timer -= frame_duration
		_walk_frame_index = (_walk_frame_index + 1) % _get_walk_frames().size()
	_apply_animation_frame(_get_walk_frames()[_walk_frame_index])


func _reset_walk_animation() -> void:
	_walk_frame_index = 0
	_walk_frame_timer = 0.0
	_sprite.rotation = 0.0
	_sprite.scale = _base_sprite_scale
	_apply_animation_frame(_get_idle_frame())


func _try_start_attack() -> void:
	if _is_rolling or _is_attacking:
		return
	if move_input != Vector2.ZERO:
		_update_sprite_direction(move_input)
		_attack_direction = move_input.normalized()
	else:
		_attack_direction = _last_movement_direction
	if _attack_direction == Vector2.ZERO:
		_attack_direction = Vector2(float(_facing_axis.x), float(_facing_axis.y)).normalized()

	_refresh_attack_profile()
	_is_attacking = true
	_attack_time_left = _active_attack_duration
	_attack_elapsed = 0.0
	_attack_effect_spawned = false
	_apply_animation_frame(_get_attack_frames()[0])
	attack_started.emit(_active_weapon, _attack_direction)


func _update_attack(delta: float) -> void:
	_attack_time_left -= delta
	_attack_elapsed += delta
	velocity = move_input * _get_current_move_speed() * _active_attack_move_multiplier

	var progress := clampf(_attack_elapsed / maxf(_active_attack_duration, 0.01), 0.0, 1.0)
	var frames := _get_attack_frames()
	var frame_index := mini(floori(progress * frames.size()), frames.size() - 1)
	_apply_animation_frame(frames[frame_index])

	if not _attack_effect_spawned and progress >= 0.46:
		_attack_effect_spawned = true
		_spawn_weapon_attack_effect()
	if _attack_time_left <= 0.0:
		_cancel_attack()


func _cancel_attack() -> void:
	_is_attacking = false
	_attack_effect_spawned = false
	velocity = Vector2.ZERO
	_reset_walk_animation()


func _try_start_roll() -> void:
	if _is_rolling or _stats == null:
		return
	if not _stats.spend_stamina(roll_stamina_cost):
		return
	if _is_attacking:
		_cancel_attack()
	_stamina_regen_delay_left = stamina_regen_delay
	_stamina_regen_accumulator = 0.0
	_roll_direction = _get_roll_direction()
	_roll_time_left = roll_duration
	_roll_elapsed = 0.0
	_is_rolling = true
	_update_sprite_direction(_roll_direction)
	_apply_animation_frame(_get_roll_frames()[0])


func _update_roll(delta: float) -> void:
	_roll_time_left -= delta
	_roll_elapsed += delta
	if _roll_time_left <= 0.0:
		_end_roll()
		return
	var roll_progress := clampf(_roll_elapsed / maxf(roll_duration, 0.01), 0.0, 1.0)
	var frames := _get_roll_frames()
	var frame_index := mini(floori(roll_progress * frames.size()), frames.size() - 1)
	_apply_animation_frame(frames[frame_index])
	var stat_roll_speed := _stats.roll_speed if _stats != null else 1.0
	velocity = _roll_direction * roll_speed * stat_roll_speed
	var squash := sin(roll_progress * PI)
	_sprite.rotation = 0.0
	_sprite.scale = _base_sprite_scale * Vector2(1.0 + 0.06 * squash, 1.0 - 0.05 * squash)


func _end_roll() -> void:
	_is_rolling = false
	velocity = Vector2.ZERO
	_sprite.rotation = 0.0
	_sprite.scale = _base_sprite_scale
	_reset_walk_animation()


func _get_roll_direction() -> Vector2:
	return move_input.normalized() if move_input != Vector2.ZERO else _last_movement_direction


func _refresh_attack_profile() -> void:
	_active_weapon = _inventory.get_equipped_weapon() if _inventory != null else null
	if _active_weapon == null:
		_active_attack_duration = 0.34
		_active_attack_move_multiplier = 0.30
		return
	var fire_rate := _stats.fire_rate if _stats != null else 1.0
	_active_attack_duration = _active_weapon.attack_duration / maxf(fire_rate, 0.1)
	_active_attack_move_multiplier = _active_weapon.attack_move_multiplier


func _spawn_weapon_attack_effect() -> void:
	var effect := ATTACK_EFFECT_SCRIPT.new() as WeaponAttackEffect
	if effect == null:
		return
	var weapon := _active_weapon
	var projectile := weapon != null and weapon.attack_style in [
		ItemData.AttackStyle.MAGIC_BOLT,
		ItemData.AttackStyle.ARROW,
		ItemData.AttackStyle.POWDER_SHOT,
	]
	effect.effect_kind = WeaponAttackEffect.EffectKind.PROJECTILE if projectile else WeaponAttackEffect.EffectKind.MELEE
	effect.direction = _attack_direction.normalized()
	effect.tint = weapon.attack_color if weapon != null else Color("f4c06c")
	effect.reach = weapon.attack_reach if weapon != null else 72.0
	effect.projectile_speed = weapon.projectile_speed if weapon != null else 600.0
	effect.lifetime = 0.72 if projectile else 0.18
	effect.global_position = global_position + effect.direction * 38.0
	get_parent().add_child(effect)


func _get_current_move_speed() -> float:
	var stat_multiplier := _stats.move_speed if _stats != null else 1.0
	return move_speed * stat_multiplier


func _update_stamina_regen(delta: float) -> void:
	if _stats == null or _stats.current_stamina >= _stats.max_stamina:
		return
	if _stamina_regen_delay_left > 0.0:
		_stamina_regen_delay_left = maxf(_stamina_regen_delay_left - delta, 0.0)
		return
	_stamina_regen_accumulator += stamina_regen_per_second * delta
	var stamina_to_restore := floori(_stamina_regen_accumulator)
	if stamina_to_restore <= 0:
		return
	_stamina_regen_accumulator -= stamina_to_restore
	_stats.restore_stamina(stamina_to_restore)


func _direction_from_axes() -> SpriteDirection:
	if _facing_axis.y < 0:
		return SpriteDirection.TOP_LEFT if _facing_axis.x < 0 else SpriteDirection.TOP_RIGHT
	return SpriteDirection.BOTTOM_LEFT if _facing_axis.x < 0 else SpriteDirection.BOTTOM_RIGHT


func _get_idle_frame() -> Vector2i:
	return _get_walk_frames()[0]


func _get_walk_frames() -> Array:
	return _get_frames(RUN_FRAME_COLUMNS)


func _get_roll_frames() -> Array:
	return _get_frames(ROLL_FRAME_COLUMNS)


func _get_attack_frames() -> Array:
	return _get_frames(ATTACK_FRAME_COLUMNS)


func _get_frames(columns: Array) -> Array:
	var row := int(sprite_direction)
	var frames: Array[Vector2i] = []
	for column in columns:
		frames.append(Vector2i(int(column), row))
	return frames


func _apply_animation_frame(frame_coords: Vector2i) -> void:
	_sprite.region_rect = Rect2(
		frame_coords.x * FRAME_SIZE.x,
		frame_coords.y * FRAME_SIZE.y,
		FRAME_SIZE.x,
		FRAME_SIZE.y
	)
