#
# Copyright (c) 2025 OpenRA Project
#
# -- w_player_animator.gd
#


class_name WPlayerAnimator

extends Node


var _body: Node2D
var _ik_rig: Node2D

var _recoil_tween: Tween


func _ready() -> void:
	
	_body = get_parent().get_node("body")
	_ik_rig = get_parent().get_node("ik_controller")
	
	_recoil_tween = Tween.new()
	add_child(_recoil_tween)


func _recoil_animate_object_position(object: Node2D, start: Vector2, end: Vector2, time: float) -> void:
	_recoil_tween.interpolate_property(object, "position", start, end, time)


const RECOIL_ANIMATION_TWEEN_TIME = 0.04
const RECOIL_ANIMATION_OBJECT_TRAVEL = Vector2(5.5, 0)
const RECOIL_ANIMATION_BODY_TRAVEL = Vector2(1, 0)


func animate_weapon_recoil() -> void:
	
	if _recoil_tween.is_active():
		_recoil_tween.stop_all()
		animate_weapon_recoil()
		return
	
	_recoil_animate_object_position(_ik_rig, Vector2.ZERO, -RECOIL_ANIMATION_OBJECT_TRAVEL, RECOIL_ANIMATION_TWEEN_TIME)
	_recoil_animate_object_position(_body, Vector2.ZERO, -RECOIL_ANIMATION_BODY_TRAVEL, RECOIL_ANIMATION_TWEEN_TIME)
	_recoil_tween.start()
	
	yield(_recoil_tween, "tween_all_completed")
	
	_ik_rig.position = Vector2.ZERO
	_body.position = Vector2.ZERO


func stop_recoil() -> void:
	_recoil_tween.stop_all()

