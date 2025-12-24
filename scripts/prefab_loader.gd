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


func create_map_prefabs(prefab_data: Dictionary, path_binds: Dictionary) -> void:
	for id in prefab_data:
		var prefab = prefab_data[id]
		var prefab_name = prefab.get("name", "")
		var prefab_path_id = prefab.get("local_path", 0)
		var prefab_transform = prefab.get("transform", Transform2D.IDENTITY)
		var prefab_parent_path = prefab.get("parent", "")
		
		if not prefab_path_id:
			continue
		
		var prefab_path = path_binds.get(prefab_path_id, "")
		var prefab_res = get_prefab(prefab_path)
		
		if not prefab_res:
			prefab_res = load_prefab(prefab_path)
			if not prefab_res:
				print_debug("Prefab layout not found")
				continue
		
		var inst = prefab_res.instance()
		inst.name = prefab_name
		inst.transform = prefab_transform
		
		var prefab_parent = Global.map.get_node_or_null(prefab_parent_path)
		if not prefab_parent:
			print_debug("Invalid prefab parent. Parenting to map root")
			prefab_parent = Global.map
		
		prefab_parent.add_child(inst)
