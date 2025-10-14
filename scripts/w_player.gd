#
# Copyright (c) 2025 OpenRA Project
#
# -- w_player.gd
#


class_name WPlayer_GD
extends WPlayer


var _camera_follow: bool


func _ready() -> void:
	if is_user():
		$area_2d.add_to_group("__roof_detect")


func _process(delta: float) -> void:
	if is_user():
		look_at(get_global_mouse_position())
	
	if is_nan(rotation):
		rotation = 0.0
	
	if is_nan(position.x) or is_nan(position.y):
		position = Vector2.ZERO

func _physics_process(delta: float) -> void:
	update_camera_follow()


func set_camera_follow(set: bool) -> void:
	_camera_follow = set


func update_camera_follow() -> void:
	if _camera_follow:
		Global.camera.position = position
