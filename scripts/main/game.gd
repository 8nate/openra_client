#
# Copyright (c) 2025 OpenRA Project
#
# -- game.gd
#


extends Node


var _mp_connection: MPConnection


func _ready() -> void:
	
	GDLogger.log_info_v("Game::_ready()")
	
	Global.root_node = self
	
	# Connect to test server
	yield(get_tree(), "idle_frame")
	connect_to_server("127.0.0.1", 4200)


func connect_to_server(address: String, port: int) -> void:
	
	_mp_connection = MPConnection.new()
	_mp_connection.set_address(address, port)
	get_tree().get_root().add_child(_mp_connection)
	Global.mp_connection = _mp_connection
