class_name PlayerCutoutRig
extends Node2D

enum RigDirection {
	TOP_LEFT,
	TOP_RIGHT,
	BOTTOM_LEFT,
	BOTTOM_RIGHT,
}

@onready var _shadow: Polygon2D = $Shadow
@onready var _back_arm_pivot: Node2D = $BackArmPivot
@onready var _back_arm: Sprite2D = $BackArmPivot/BackArm
@onready var _back_leg_pivot: Node2D = $BackLegPivot
@onready var _back_leg: Sprite2D = $BackLegPivot/BackLeg
@onready var _body_pivot: Node2D = $BodyPivot
@onready var _body: Sprite2D = $BodyPivot/Body
@onready var _front_leg_pivot: Node2D = $FrontLegPivot
@onready var _front_leg: Sprite2D = $FrontLegPivot/FrontLeg
@onready var _front_arm_pivot: Node2D = $FrontArmPivot
@onready var _front_arm: Sprite2D = $FrontArmPivot/FrontArm
@onready var _head_pivot: Node2D = $HeadPivot
@onready var _head: Sprite2D = $HeadPivot/Head

var _direction := RigDirection.BOTTOM_RIGHT
var _phase := 0.0


func play_idle(direction: int) -> void:
	_direction = direction
	_phase = 0.0
	_apply_pose(Vector2.ZERO, 0.0, 0.0, 0.0, 0.0)


func play_walk(direction: int, frame_index: int, frame_count: int) -> void:
	_direction = direction
	var count := maxi(frame_count, 1)
	_phase = float(frame_index % count) / float(count) * TAU
	_apply_walk_phase(_phase)


func play_walk_phase(direction: int, phase: float) -> void:
	_direction = direction
	_phase = phase
	_apply_walk_phase(_phase)


func _apply_walk_phase(phase: float) -> void:
	var bob := sin(phase * 2.0) * 1.5
	var swing := sin(phase) * 0.36
	var arm_swing := sin(phase + PI) * 0.28
	_apply_pose(Vector2(0.0, bob), swing, -swing, arm_swing, -arm_swing)


func play_attack(direction: int, progress: float) -> void:
	_direction = direction
	var p := clampf(progress, 0.0, 1.0)
	var windup := sin(p * PI)
	var strike := sin(clampf((p - 0.18) / 0.52, 0.0, 1.0) * PI)
	var sign := _facing_sign()
	var body_lean := Vector2(sign.x * 4.0 * strike, -1.5 * windup)
	_apply_pose(body_lean, -0.14, 0.10, 0.10 + 0.85 * strike, -0.10)
	_front_arm_pivot.position += Vector2(sign.x * 7.0 * strike, -4.0 * strike)
	_head_pivot.position += Vector2(sign.x * 2.0 * strike, -1.0 * windup)


func play_roll(direction: int, progress: float) -> void:
	_direction = direction
	var p := clampf(progress, 0.0, 1.0)
	var squash := sin(p * PI)
	var sign := _facing_sign()
	var lean := sin(p * PI * 0.9)
	_apply_pose(Vector2(sign.x * 5.0 * lean, 5.5 * squash), -0.55, -0.42, 0.70, -0.70)
	_body_pivot.rotation = deg_to_rad(8.0) * sign.x * lean
	_head_pivot.rotation = deg_to_rad(6.0) * sign.x * lean
	_body_pivot.scale = Vector2(1.0 + 0.08 * squash, 1.0 - 0.12 * squash)
	_head_pivot.scale = Vector2(1.0 + 0.06 * squash, 1.0 - 0.10 * squash)


func _apply_pose(body_offset: Vector2, back_leg_rot: float, front_leg_rot: float, front_arm_rot: float, back_arm_rot: float) -> void:
	var sign := _facing_sign()
	scale.x = absf(scale.x) * sign.x

	_shadow.position = Vector2.ZERO
	_shadow.scale = Vector2(1.0, 1.0)

	_body_pivot.position = Vector2(0.0, -36.0) + body_offset
	_body_pivot.rotation = deg_to_rad(sign.y * -1.5)
	_body_pivot.scale = Vector2.ONE
	_body.position = Vector2.ZERO

	_head_pivot.position = Vector2(sign.x * 2.0, -72.0) + body_offset * 0.65
	_head_pivot.rotation = deg_to_rad(sign.x * 1.5)
	_head_pivot.scale = Vector2.ONE
	_head.position = Vector2.ZERO

	_back_arm_pivot.position = Vector2(-29.0, -42.0) + body_offset * 0.8
	_back_arm_pivot.rotation = back_arm_rot
	_back_arm.position = Vector2(0.0, 27.0)

	_front_arm_pivot.position = Vector2(29.0, -42.0) + body_offset * 0.8
	_front_arm_pivot.rotation = front_arm_rot
	_front_arm.position = Vector2(0.0, 27.0)

	_back_leg_pivot.position = Vector2(-17.0, -8.0) + body_offset * 0.5
	_back_leg_pivot.rotation = back_leg_rot
	_back_leg.position = Vector2(0.0, 30.0)

	_front_leg_pivot.position = Vector2(18.0, -8.0) + body_offset * 0.5
	_front_leg_pivot.rotation = front_leg_rot
	_front_leg.position = Vector2(0.0, 30.0)

	_apply_depth_for_direction(sign)


func _apply_depth_for_direction(sign: Vector2) -> void:
	var looking_up := sign.y < 0.0
	_back_arm_pivot.z_index = -3
	_back_leg_pivot.z_index = -2
	_body_pivot.z_index = 0
	_front_leg_pivot.z_index = 1
	_front_arm_pivot.z_index = 2
	_head_pivot.z_index = 3

	if looking_up:
		# Facing away should tuck the face behind the body a bit, but not bury the
		# entire head. Keeping the head close to the body prevents the old
		# disconnected "parts are falling apart" look.
		_head_pivot.z_index = 1
		_body_pivot.z_index = 2
		_back_arm_pivot.z_index = 3
		_front_arm_pivot.z_index = 4


func _facing_sign() -> Vector2:
	match _direction:
		RigDirection.TOP_LEFT:
			return Vector2(-1.0, -1.0)
		RigDirection.TOP_RIGHT:
			return Vector2(1.0, -1.0)
		RigDirection.BOTTOM_LEFT:
			return Vector2(-1.0, 1.0)
	return Vector2(1.0, 1.0)
