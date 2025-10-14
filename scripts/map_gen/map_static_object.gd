#
# Copyright (c) 2025 OpenRA Project
#
# -- map_static_object.gd
#

class_name MapStaticObject

extends Node2D

var texture_path: String

var _texture_renderer = Sprite.new()


func _ready() -> void:
	add_child(_texture_renderer)
	
	if not texture_path:
		return
	
	var res = AssetLoader.get_resource(texture_path)
	_texture_renderer.texture = res
