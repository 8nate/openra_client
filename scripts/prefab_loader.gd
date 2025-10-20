#
# Copyright (c) 2025 OpenRA Project
#
# -- prefab_loader.gd
#


extends Node


var _load_table: Dictionary


func load_prefab(path: String) -> PackedScene:
	if not path.ends_with(".tscn"):
		return null
	var res = load(path)
	_load_table[path] = res
	return res


func get_prefab(path: String) -> PackedScene:
	return _load_table.get(path, null)
