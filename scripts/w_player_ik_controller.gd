#
# Copyright (c) 2025 OpenRA Project
#
# -- w_player_ik_controller.gd
#


class_name WPlayerIKController

extends Node2D


var _arm_left_node: Node2D
var _hand_left_node: Node2D
var _arm_left_sprite: Sprite

var _arm_right_node: Node2D
var _hand_right_node: Node2D
var _arm_right_sprite: Sprite

var _weapon_node: Sprite


var _current_rest = {
	arm_left = {
		position = Vector2(),
		rotation = 0.0,
	},
	arm_right = {
		position = Vector2(),
		rotation = 0.0
	},
	weapon = {
		position = Vector2(),
		rotation = 0.0
	}
}

var _sk_offsets = {
	arm_left = {
		position = Vector2(),
		rotation = 0.0
	},
	arm_right = {
		position = Vector2(),
		rotation = 0.0
	}
}

var _sk_sway_data = {
	direction = 0,
	force = 0.0,
	mouse_pos = Vector2.ZERO,
	mouse_pos_last = Vector2.ZERO,
	mouse_speed = Vector2.ZERO,
	last_input = 0.0,
	last_delta = 0.0
}

var _sway_offset := 0.0


const ARM_EXTEND_LIMIT := 10.0


func _ready() -> void:
	_arm_left_node = get_node("arm_left")
	_hand_left_node = get_node("arm_left/hand")
	_arm_left_sprite = get_node("arm_left/sprite")
	_arm_right_node = get_node("arm_right")
	_hand_right_node = get_node("arm_right/hand")
	_arm_right_sprite = get_node("arm_right/sprite")
	_weapon_node = get_node("weapon")


func _apply_rest() -> void:
	_arm_left_node.position  = _current_rest.arm_left.position
	_arm_left_node.rotation  = _current_rest.arm_left.rotation
	_arm_right_node.position = _current_rest.arm_right.position
	_arm_right_node.rotation = _current_rest.arm_right.rotation
	_weapon_node.offset      = _current_rest.weapon.position
	_weapon_node.rotation    = _current_rest.weapon.rotation


func update_ik_rest_values(resource: LocalWeaponDefinition) -> void:
	_current_rest.arm_left.position = resource.arm_left_position
	_current_rest.arm_left.rotation = deg2rad(resource.arm_left_angle)
	_current_rest.arm_right.position = resource.arm_right_position
	_current_rest.arm_right.rotation = deg2rad(resource.arm_right_angle)
	_current_rest.weapon.position = resource.weapon_position
	_current_rest.weapon.rotation = deg2rad(resource.weapon_rotation)
	_apply_rest()


func _physics_process(delta: float) -> void:
	
	if not get_parent().is_user():
		_arm_left_node.position = _current_rest.arm_left.position + Vector2(0.5 * ARM_EXTEND_LIMIT, 0)
		_arm_right_node.position = _current_rest.arm_right.position + Vector2(0.5 * ARM_EXTEND_LIMIT, 0)
		return
	
	var mouse_ss = get_tree().get_root().get_mouse_position() # screen space mouse pos (relative to viewport)
	var vp_size = OS.get_window_size()
	var vp_center = vp_size / 2.0
	var mouse_perc = mouse_ss / vp_size * 100.0
	
	# IK Extension (pushing and pulling)
	var ext_amt = (Vector2(50.0, 50.0).distance_to(mouse_perc) * 2.0) / 100.0 # mouse distance from screen center
	
	_sk_offsets.arm_left.position.x  = ext_amt * ARM_EXTEND_LIMIT
	_sk_offsets.arm_right.position.x = ext_amt * ARM_EXTEND_LIMIT
	
	_sway_offset = lerp(_sway_offset, _sk_sway_data.force * _sk_sway_data.direction, delta * 10.0)
	
	_sk_offsets.arm_left.rotation = deg2rad(_sway_offset)
	_sk_offsets.arm_right.rotation = deg2rad(_sway_offset)
	
	var hand_l_pos = to_local(_hand_left_node.global_position).rotated(-rotation)
	var hand_r_pos = to_local(_hand_right_node.global_position).rotated(-rotation)
	var hand_pos_median = (hand_l_pos.y + hand_r_pos.y) / 2.0
	
	_weapon_node.position = Vector2(hand_l_pos.x, hand_pos_median)
	_weapon_node.rotation = Vector2.ZERO.angle_to_point(_weapon_node.position) - _current_rest.weapon.rotation
	
	var arm_l_angle = _arm_left_node.global_position.angle_to_point(_hand_left_node.global_position)
	var arm_r_angle = _arm_right_node.global_position.angle_to_point(_hand_right_node.global_position)
	_arm_left_sprite.global_rotation = arm_l_angle - (PI/2)
	_arm_right_sprite.global_rotation = arm_r_angle - (PI/2)
	
	# Push final IK transforms to renderers
	_arm_left_node.position = _current_rest.arm_left.position + _sk_offsets.arm_left.position
	_arm_right_node.position = _current_rest.arm_right.position + _sk_offsets.arm_right.position
	_arm_left_node.rotation = _current_rest.arm_left.rotation + _sk_offsets.arm_left.rotation
	_arm_right_node.rotation = _current_rest.arm_right.rotation + _sk_offsets.arm_right.rotation


func _eq_is_clockwise(c: Vector2, p1: Vector2, p2: Vector2) -> bool:
	return ((p1.x - c.x) * (p2.y - c.y) - (p1.y - c.y) * (p2.x - c.x)) > 0


func _input(event: InputEvent) -> void:
	
	if not get_parent().is_user():
		return
	
	if event is InputEventMouseMotion:
		_sk_sway_data.last_input = _sk_sway_data.last_delta
		_sk_sway_data.mouse_speed = event.speed
		_sk_sway_data.mouse_pos_last = _sk_sway_data.mouse_pos
		_sk_sway_data.mouse_pos = event.position
		
		var dir = -1
		var vp_center = OS.get_window_size() / 2.0
		
		if _eq_is_clockwise(vp_center, _sk_sway_data.mouse_pos_last, _sk_sway_data.mouse_pos):
			dir = 1
		
		_sk_sway_data.direction = dir


const SWAY_FORCE_MAX = 200.0

func _process(delta: float) -> void:
	
	if not get_parent().is_user():
		return
	
	if _sk_sway_data.last_input < _sk_sway_data.last_delta:
		_sk_sway_data.direction = 0
		_sk_sway_data.mouse_speed = Vector2.ZERO
	
	_sk_sway_data.last_delta += delta
	
	_sk_sway_data.force = lerp(
		_sk_sway_data.force,
		_sk_sway_data.mouse_speed.length() / 200.0,
		delta * 10.0
	)
	
	_sk_sway_data.force = clamp(_sk_sway_data.force, 0, SWAY_FORCE_MAX)
