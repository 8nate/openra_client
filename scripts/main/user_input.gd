#
# Copyright (c) 2025 OpenRA Project
#
# -- user_input.gd
#


extends Node


var _move_dir: Vector2
var _look_angle: float
var _reload: bool
var _interact: bool
var _drop_item: bool
var _actuate: bool
var _actuate_oneshot: bool
var _loadout_slot: int

var _input_packet = InputPacket.new()

var disabled = false


func get_input_packet() -> InputPacket:
	
	_input_packet.move_direction  = _move_dir
	_input_packet.look_angle      = _look_angle
	_input_packet.reload          = _reload
	_input_packet.interact        = _interact
	_input_packet.drop_item       = _drop_item
	_input_packet.actuate         = _actuate
	_input_packet.actuate_oneshot = _actuate_oneshot
	_input_packet.loadout_slot    = _loadout_slot
	
	return _input_packet


func _physics_process(_delta: float) -> void:
	if disabled:
		_move_dir = Vector2.ZERO
		_look_angle = 0.0
		_reload = false
		_interact = false
		_drop_item = false
		_actuate = false
		_actuate_oneshot = false
		return
	
	_move_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	var center = Global.input_rect.center
	var mpos = get_viewport().get_mouse_position()
	
	_look_angle = center.angle_to_point(mpos) + PI # PI=180d
	
	if is_nan(_look_angle):
		_look_angle = 0.0
	
	if Input.is_action_just_pressed("reload"):
		_reload = true
	
	if Input.is_action_just_pressed("interact"):
		_interact = true
	
	if Input.is_action_just_pressed("drop_item"):
		_drop_item = true
	
	if Input.is_action_pressed("actuate"):
		_actuate = true
	
	if Input.is_action_just_pressed("actuate"):
		_actuate_oneshot = true
	
	
	# loadout slot triggering
	
	if Input.is_action_just_pressed("loadout0"):
		_loadout_slot = 0
	
	if Input.is_action_just_pressed("loadout1"):
		_loadout_slot = 1
	
	if Input.is_action_just_pressed("loadout2"):
		_loadout_slot = 2
	
	if Input.is_action_just_pressed("loadout3"):
		_loadout_slot = 3


func enable() -> void:
	disabled = false

func disable() -> void:
	disabled = true

func frame_reset() -> void:
	_reload = false
	_interact = false
	_drop_item = false
	_actuate = false
	_actuate_oneshot = false
