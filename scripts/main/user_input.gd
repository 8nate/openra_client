#
# Copyright (c) 2025 OpenRA Project
#
# -- user_input.gd
#


extends Node


var _move_dir: Vector2
var _look_angle: float


var _input_packet = InputPacket.new()


func get_input_packet() -> InputPacket:
	_input_packet.move_direction = _move_dir
	_input_packet.look_angle = _look_angle
	return _input_packet


func _physics_process(delta: float) -> void:
	_move_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	var center = Global.input_rect.center
	var mpos = get_viewport().get_mouse_position()
	
	_look_angle = center.angle_to_point(mpos) + PI # PI=180d
	
	if is_nan(_look_angle):
		_look_angle = 0.0
