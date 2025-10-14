#
# Copyright (c) 2025 OpenRA Project
#
# -- mp_map_sync.gd
#


extends Node


var _entity_table := { }


func _ready() -> void:
	
	WorldSync.connect("update_map_entity", self, "_update_entity")
	


func _update_entity(path: String, position: Vector2, rotation: float, texture_path: String) -> void:
	var entity = null
	if _entity_table.has(path):
		entity = _entity_table[path]
	else:
		entity = WTexEntity.new()
		Global.map.add_child(entity)
		_entity_table[path] = entity
	
	entity.position = position
	entity.rotation = rotation
	entity.texture_path = texture_path
	
	prints(path, position, rotation, texture_path)
