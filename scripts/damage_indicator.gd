#
# Copyright (c) 2025 OpenRA Project
#
# -- damage_indicator.gd
#


extends Node2D


var _emit = false
var _emit_dir = Vector2.ZERO
var _emit_rot = 0.0



func _get_rand_dir() -> Vector2:
	var ret = Vector2.UP * (20 + (randi() % 15))
	var rand_angle = rand_range(-deg2rad(15), deg2rad(15))
	ret = ret.rotated(rand_angle)
	return position + ret


func _get_rand_rot() -> float:
	return rand_range(-deg2rad(15), deg2rad(15))


func set_value(value: int) -> void:
	$label.text = str(value)


func emit() -> void:
	_emit = true
	_emit_dir = _get_rand_dir()
	_emit_rot = _get_rand_rot()

func _physics_process(delta: float) -> void:
	if _emit:
		position = position.linear_interpolate(_emit_dir, delta * 32)
		rotation = lerp_angle(rotation, _emit_rot, delta * 32)
