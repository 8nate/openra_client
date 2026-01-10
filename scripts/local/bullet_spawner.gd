#
# Copyright (c) 2025 OpenRA Project
#
# -- bullet_spawner.gd
#


class_name BulletSpawner

extends Node


const _w_bullet_local_scene = preload("res://layouts/w_bullet.tscn")

var _instance_map := { }


func _ready() -> void:
	WorldSync.connect("create_missing_bullet", self, "spawn_local_bullet")
	WorldSync.connect("delete_bullet_object", self, "delete_local_bullet")


var _missing_bullet_state = WBulletState.new()

func spawn_local_bullet(id: int, state_data: Array = []) -> WBulletLocal:
	
	var wb = _w_bullet_local_scene.instance()
	wb.name = str(id)
	wb.set_id(id)
	
	if not state_data.empty():
		_missing_bullet_state.from_packed(state_data)
		wb.type = _missing_bullet_state.type
	
	add_child(wb)
	_instance_map[id] = wb
	
	return wb


func get_bullet(id: int) -> WBulletLocal:
	if _instance_map.has(id):
		return _instance_map[id]
	return null


func delete_local_bullet(id: int) -> void:
	
	if not _instance_map.has(id):
		return
		
	var wb = _instance_map.get(id)
	_instance_map.erase(id)
	
	if wb.has_method("destroy"):
		wb.destroy()
	else:
		wb.queue_free()


func clear_instances() -> void:
	for id in _instance_map:
		var inst = _instance_map[id]
		inst.queue_free()
	_instance_map = {}
