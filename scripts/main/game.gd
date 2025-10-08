#
# Copyright (c) 2025 OpenRA Project
#
# -- game.gd
#


extends Node

var _mp_connection: MPConnection


func _ready() -> void:
	
	GDLogger.log_info_v("Game::_ready()")
	
	yield(get_tree(), "idle_frame") # wait until scene tree is done being setup
	
	# Attach viewport controller to primary camera
	Global.camera.set_viewport_controller("/root/game/viewport_controller")
	Global.camera.current = true
	
	connect_to_server("127.0.0.1", 4200)



func connect_to_server(address: String, port: int) -> void:
	
	_mp_connection = MPConnection.new()
	_mp_connection.set_address(address, port)
	get_tree().get_root().add_child(_mp_connection)
	Global.mp_connection = _mp_connection
