class_name PlayerController
extends CharacterBody2D

signal facing_changed(facing_direction: FacingDirection)

enum FacingDirection {
	UP_RIGHT,
	UP_LEFT,
	DOWN_LEFT,
	DOWN_RIGHT,
}

const FRAME_SIZE := Vector2i(64, 64)
const FRAME_UP_RIGHT := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)]
const FRAME_UP_LEFT := [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1)]
const FRAME_DOWN_LEFT := [Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2)]
const FRAME_DOWN_RIGHT := [Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3), Vector2i(3, 3)]

@export var move_speed: float = 260.0
@export var walk_frames_per_second: float = 8.0
@export var roll_speed: float = 430.0
@export var roll_duration: float = 0.28
@export var roll_stamina_cost: int = 15
@export var stamina_regen_delay: float = 2.5
@export var stamina_regen_per_second: float = 35.0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _stats := get_node_or_null("Stats") as PlayerStats

var move_input: Vector2 = Vector2.ZERO
var facing_direction := FacingDirection.DOWN_RIGHT

var _facing_axis := Vector2i(1, 1)
var _walk_frame_index := 0
var _walk_frame_timer := 0.0
var _base_sprite_scale := Vector2.ONE
var _is_rolling := false
var _roll_direction := Vector2.ZERO
var _roll_time_left := 0.0
var _roll_elapsed := 0.0
var _roll_spin_direction := 1.0
var _stamina_regen_delay_left := 0.0
var _stamina_regen_accumulator := 0.0


func _ready() -> void:
	_base_sprite_scale = _sprite.scale
	_sprite.region_enabled = true
	_apply_animation_frame(_get_idle_frame())


func _physics_process(delta: float) -> void:
	move_input = Input.get_vector("move_left", "move_right", "move_up", "move_down")

	if Input.is_action_just_pressed("dodge"):
		_try_start_roll()

	if _is_rolling:
		_update_roll(delta)
	else:
		velocity = move_input * move_speed

		if move_input != Vector2.ZERO:
			_update_facing(move_input)
			_update_walk_animation(delta)
		else:
			_reset_walk_animation()

	move_and_slide()
	_update_stamina_regen(delta)


func _update_facing(input_direction: Vector2) -> void:
	if input_direction.x < 0.0:
		_facing_axis.x = -1
	elif input_direction.x > 0.0:
		_facing_axis.x = 1

	if input_direction.y < 0.0:
		_facing_axis.y = -1
	elif input_direction.y > 0.0:
		_facing_axis.y = 1

	var next_facing := _facing_from_axis()
	if next_facing == facing_direction:
		return

	facing_direction = next_facing
	_walk_frame_index = 0
	_walk_frame_timer = 0.0
	facing_changed.emit(facing_direction)


func _update_walk_animation(delta: float) -> void:
	_walk_frame_timer += delta

	var frame_duration := 1.0 / maxf(walk_frames_per_second, 1.0)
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


func _try_start_roll() -> void:
	if _is_rolling or _stats == null:
		return
	if not _stats.spend_stamina(roll_stamina_cost):
		return

	_stamina_regen_delay_left = stamina_regen_delay
	_stamina_regen_accumulator = 0.0
	_roll_direction = _get_roll_direction()
	_roll_time_left = roll_duration
	_roll_elapsed = 0.0
	_roll_spin_direction = -1.0 if _roll_direction.x < 0.0 else 1.0
	_is_rolling = true
	_update_facing(_roll_direction)
	_apply_animation_frame(_get_idle_frame())


func _update_roll(delta: float) -> void:
	_roll_time_left -= delta
	_roll_elapsed += delta

	if _roll_time_left <= 0.0:
		_end_roll()
		return

	var stat_roll_speed := 1.0
	if _stats != null:
		stat_roll_speed = _stats.roll_speed

	velocity = _roll_direction * roll_speed * stat_roll_speed
	_update_roll_visual()


func _end_roll() -> void:
	_is_rolling = false
	velocity = Vector2.ZERO
	_sprite.rotation = 0.0
	_sprite.scale = _base_sprite_scale
	_reset_walk_animation()


func _update_roll_visual() -> void:
	var roll_progress := 1.0 - (_roll_time_left / maxf(roll_duration, 0.01))
	var squash := sin(roll_progress * PI)
	_sprite.rotation = _roll_spin_direction * TAU * 1.25 * roll_progress
	_sprite.scale = _base_sprite_scale * Vector2(1.0 + 0.10 * squash, 1.0 - 0.08 * squash)


func _get_roll_direction() -> Vector2:
	if move_input != Vector2.ZERO:
		return move_input.normalized()

	return Vector2(float(_facing_axis.x), float(_facing_axis.y)).normalized()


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


func _facing_from_axis() -> FacingDirection:
	if _facing_axis.y < 0:
		return FacingDirection.UP_LEFT if _facing_axis.x < 0 else FacingDirection.UP_RIGHT

	return FacingDirection.DOWN_LEFT if _facing_axis.x < 0 else FacingDirection.DOWN_RIGHT


func _get_idle_frame() -> Vector2i:
	return _get_walk_frames()[0]


func _get_walk_frames() -> Array:
	match facing_direction:
		FacingDirection.UP_RIGHT:
			return FRAME_UP_RIGHT
		FacingDirection.UP_LEFT:
			return FRAME_UP_LEFT
		FacingDirection.DOWN_LEFT:
			return FRAME_DOWN_LEFT
		_:
			return FRAME_DOWN_RIGHT


func _apply_animation_frame(frame_coords: Vector2i) -> void:
	_sprite.region_rect = Rect2(
		frame_coords.x * FRAME_SIZE.x,
		frame_coords.y * FRAME_SIZE.y,
		FRAME_SIZE.x,
		FRAME_SIZE.y
	)
