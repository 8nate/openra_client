#
# Copyright (c) 2025 OpenRA Project
#
# -- camera_handler.gd
#


extends Node

var _follow_target: WPlayer_GD


func set_camera_follow_target(target: WPlayer_GD) -> void:
	if is_instance_valid(_follow_target):
		_follow_target.set_camera_follow(false)
	_follow_target = target
	_follow_target.set_camera_follow(true)


func follow_update() -> void:
	if is_instance_valid(_follow_target):
		_follow_target.update_camera_follow()
