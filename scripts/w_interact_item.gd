#
# Copyright (c) 2025 OpenRA Project
#
# -- w_interact_item.gd
#


extends Node2D


var item_id: String


func _ready() -> void:
	var res = WeaponDefHandler.get_def_resource(item_id)
	
	if not is_instance_valid(res):
		return
	
	$weapon_tex.texture = res.get_full_texture()
	
