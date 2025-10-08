#
# Copyright (c) 2025 OpenRA Project
#
# -- player_spawner.gd
#


class_name PlayerSpawner

extends Node


const _w_player_local_scene = preload("res://layouts/w_player.tscn")

var _instance_array := [ ]


func _ready() -> void:
	WorldSync.connect("create_missing_player", self, "spawn_local_player")


func spawn_local_player(id: int) -> WPlayer:
	
	var wp = _w_player_local_scene.instance()
	wp.name = str(id)
	wp.set_id(id) 
	
	if id == Global.mp_connection.get_network_id():
		wp.set_user(true)
		CameraHandler.set_camera_follow_target(wp)
	
	add_child(wp)
	_instance_array.append(wp)
	
	return wp


func get_local_player(id: int) -> WPlayer:
	if not _instance_array.has(id):
		return null
	return _instance_array[id]



func get_user_player() -> WPlayer:
	return get_local_player(Global.mp_connection.get_network_id())
