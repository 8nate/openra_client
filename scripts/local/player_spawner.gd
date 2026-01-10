#
# Copyright (c) 2025 OpenRA Project
#
# -- player_spawner.gd
#


class_name PlayerSpawner

extends Node


const _w_player_local_scene = preload("res://layouts/w_player.tscn")
const _nametag_scene = preload("res://layouts/hud/nametag.tscn")

var _instance_map := { }


func _ready() -> void:
	WorldSync.connect("create_missing_player", self, "spawn_local_player")


var _missing_player_state = WPlayerState.new()

func spawn_local_player(id: int, state_data: Array = []) -> WPlayer:
	
	var wp = _w_player_local_scene.instance()
	wp.name = str(id)
	wp.set_id(id)
	
	if id == Global.mp_connection.get_network_id():
		wp.set_user(true)
		CameraHandler.set_camera_follow_target(wp)
	
	add_child(wp)
	_instance_map[id] = wp
	
	if not state_data.empty():
		_missing_player_state.from_packed(state_data)
		wp.set_weapon(_missing_player_state.weapon_id)
		wp.position  = _missing_player_state.position
		wp.rotation  = _missing_player_state.rotation
		wp.alive     = _missing_player_state.alive
	
	var nametag = _nametag_scene.instance()
	nametag.name = str(id)
	nametag.set_follow_node(wp)
	Global.nametag_container.add_child(nametag)
	
	return wp


func get_local_player(id: int) -> WPlayer:
	if not _instance_map.has(id):
		return null
	return _instance_map[id]



func get_user_player() -> WPlayer:
	return get_local_player(Global.mp_connection.get_network_id())


func clear_instances() -> void:
	for id in _instance_map:
		var inst = _instance_map[id]
		inst.queue_free()
	_instance_map = {}
