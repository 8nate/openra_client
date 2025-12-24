#
# Copyright (c) 2025 OpenRA Project
#
# -- w_player.gd
#


class_name WPlayer_GD
extends WPlayer


var _camera_follow: bool

var _ik_controller: WPlayerIKController
var _animator: WPlayerAnimator
var _muzzle_flash: CPUParticles2D
var _weapon_sound: AudioStream


# TODO: Reimplement in C++
var _walk_loop_active = false
var _walk_loop_last_pos = Vector2.ZERO
var _walk_loop_timer = Timer.new()

const WALK_STEP_INTERVAL = 0.35

var _walk_sway_dir = 0.0
var _walk_sway_bounce = 1
var _walk_sway_offset = Vector2.ZERO
var _walk_sway_cam_offset = Vector2.ZERO


var _walk_sound_preloads = [
	preload("res://assets/audio_stream/walk_0.wav"),
	preload("res://assets/audio_stream/walk_1.wav"),
	preload("res://assets/audio_stream/walk_2.wav"),
	preload("res://assets/audio_stream/walk_3.wav"),
	preload("res://assets/audio_stream/walk_4.wav"),
	preload("res://assets/audio_stream/walk_5.wav"),
	preload("res://assets/audio_stream/walk_6.wav"),
]


func _ready() -> void:
	
	_animator = get_node_or_null("animator")
	_ik_controller = get_node_or_null("ik_controller")
	_muzzle_flash = get_node_or_null("%muzzle_flash")
	
	if is_user():
		$area_2d.add_to_group("__roof_detect")
	
	_walk_loop_timer.wait_time = WALK_STEP_INTERVAL
	_walk_loop_timer.autostart = true
	_walk_loop_timer.connect("timeout", self, "_walk_loop_step")
	
	add_child(_walk_loop_timer)


func _process(_delta: float) -> void:
	if is_user():
		look_at(get_global_mouse_position())
	
	if is_nan(rotation):
		rotation = 0.0
	
	if is_nan(position.x) or is_nan(position.y):
		position = Vector2.ZERO


func _physics_process(delta: float) -> void:
	update_camera_follow()
	
	# Walk sound
	var _walk_diff = _walk_loop_last_pos - position
	var _walk_displace = _walk_diff.abs()
	
	if _walk_displace.x > 0.1 or _walk_displace.y > 0.1:
		
		if not _walk_loop_active:
			_walk_loop_step()
			_walk_loop_timer.start()
		_walk_loop_active = true
	else:
		_walk_loop_active = false
	
	_ik_controller.position = lerp(_ik_controller.position, _walk_sway_offset, delta * 5.0)
	_walk_loop_last_pos = position


func _walk_loop_step() -> void:
	if _walk_loop_active:
		var idx = randi() % _walk_sound_preloads.size()
		var sound = _walk_sound_preloads[idx]
		var audio_source = AudioHandler.create_audio_source(sound, position)
		audio_source.play()
		
		_walk_sway_bounce *= -1
		
		_walk_sway_offset = Vector2(0, 2.0 * _walk_sway_bounce)
		_walk_sway_cam_offset = Vector2(0, -8.0 * _walk_sway_bounce)
	
	else:
		_walk_sway_offset = Vector2.ZERO
		_walk_sway_cam_offset = Vector2.ZERO


func set_camera_follow(set: bool) -> void:
	_camera_follow = set

func update_camera_follow() -> void:
	if _camera_follow:
		Global.camera.position = position


func _set_weapon_texture(tex: Texture) -> void:
	$"%weapon".texture = tex

func set_weapon(weap_id: String) -> void:
	
	if weap_id == weapon_id:
		return
	
	weapon_id = weap_id
	
	_muzzle_flash.emitting = false
	
	var weapon = WeaponDefHandler.get_def_resource(weap_id)
	if not is_instance_valid(weapon):
		weapon = WeaponDefHandler.get_def_resource("")
	
	_weapon_sound = weapon.get_audio_stream()
	
	_animator.stop_recoil()
	_ik_controller.update_ik_rest_values(weapon)
	
	# slight hack because I don't feel like updating the muzzle flash with the ik
	_muzzle_flash.position = weapon.muzzle_position
	
	var top_tex = weapon.get_top_texture()
	_set_weapon_texture(top_tex)


func weapon_recoil_animation() -> void:
	if not is_instance_valid(_animator):
		return
	
	_animator.animate_weapon_recoil()


func muzzle_flash() -> void:
	if not is_instance_valid(_muzzle_flash):
		return
	_muzzle_flash.emitting = true


func damage_tick() -> void:
	$damage_outline/animation_player.stop()
	$damage_outline/animation_player.play("tick")


func play_weapon_sound() -> void:
	if not is_instance_valid(_weapon_sound):
		return
	
	var audio_source = AudioHandler.create_audio_source(_weapon_sound, position)
	audio_source.play()


func disable() -> void:
	hide()

func enable() -> void:
	show()
