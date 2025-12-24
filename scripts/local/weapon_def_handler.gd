#
# Copyright (c) 2025 OpenRA Project
#
# -- weapon_def_handler.gd
#


extends Node


var _definition_pool = { }


func _ready() -> void:
	var ddef = AssetLoader.load("res://data/lwd_default.tres")
	_definition_pool[""] = ddef


func load_files() -> void:
	var dir = Directory.new()
	if dir.open("res://data") != OK:
		return
	
	dir.list_dir_begin()
	var fn = dir.get_next()
	
	while fn != "":
		if dir.current_is_dir():
			fn = dir.get_next()
			continue
		
		if fn.begins_with("lwd_"):
			
			if fn == "lwd_default.tres":
				fn = dir.get_next()
				continue
			
			var fn_rel = "res://data/" + fn
			var res = AssetLoader.load(fn_rel)
			if is_instance_valid(res) and res is LocalWeaponDefinition:
				_definition_pool[res.name] = res
				res.load_textures()
		
		fn = dir.get_next()


func get_def_resource(id: String) -> LocalWeaponDefinition:
	return _definition_pool.get(id)
