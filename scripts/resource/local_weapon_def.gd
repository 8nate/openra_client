#
# Copyright (c) 2025 OpenRA Project
#
# -- local_weapon_def.gd
#


class_name LocalWeaponDefinition
extends Resource


export var name: String
export var display_name: String

export var arm_left_position: Vector2
export var arm_left_angle: float

export var arm_right_position: Vector2
export var arm_right_angle: float

export var weapon_position: Vector2
export var weapon_rotation: float

export var muzzle_position: Vector2
export var added_zoom: Vector2

export var audio_stream_path: String

export var override_texture_path_full: String
export var override_texture_path_top: String


var _audio_stream: AudioStream

var _tex_res_full: Texture
var _tex_res_top: Texture

const WEAPON_TEXTURE_BASE_DIR = "res://assets/weapons/"
const WEAPON_TOP_TEXTURE_BASE_DIR = "res://assets/weapons/top/"
const DEFAULT_TEXTURE_PATH_EXT = ".png"
const DEFAULT_TOP_TEXTURE_PATH_EXT = ".svg"


func load_textures() -> void:
	
	# Load audio stream
	if not audio_stream_path.empty():
		if not AssetLoader.has_resource(audio_stream_path):
			_audio_stream = AssetLoader.load(audio_stream_path)
		else:
			_audio_stream = AssetLoader.get_resource(audio_stream_path)
	
	
	var tex_full_path = WEAPON_TEXTURE_BASE_DIR + name + DEFAULT_TEXTURE_PATH_EXT
	var tex_top_path = WEAPON_TOP_TEXTURE_BASE_DIR + name + DEFAULT_TOP_TEXTURE_PATH_EXT
	
	# Set overrides if necessary
	if not override_texture_path_full.empty():
		tex_full_path = override_texture_path_full
	
	if not override_texture_path_top.empty():
		tex_top_path = override_texture_path_top
	
	
	if not tex_full_path.empty():
		if not AssetLoader.has_resource(tex_full_path):
			_tex_res_full = AssetLoader.load(tex_full_path)
		else:
			_tex_res_full = AssetLoader.get_resource(tex_full_path)
	
	if not tex_top_path.empty():
		if not AssetLoader.has_resource(tex_top_path):
			_tex_res_top = AssetLoader.load(tex_top_path)
		else:
			_tex_res_top = AssetLoader.get_resource(tex_top_path)


func get_audio_stream() -> AudioStream:
	return _audio_stream

func get_full_texture() -> Texture:
	return _tex_res_full

func get_top_texture() -> Texture:
	return _tex_res_top
