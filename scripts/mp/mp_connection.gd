#
# Copyright (c) 2025 OpenRA Project
#
# -- mp_connection.gd
#


class_name MPConnection
extends Node


var _transfer_layer: WebSocketClient


var _server_address = {
	ip = "",
	port = 0,
	secure = 0
}

func _construct_server_url() -> String:
	var p = "ws"
	if _server_address.secure:
		p = "wss"
	return "%s://%s:%d" % [p, _server_address.ip, _server_address.port]



func _init() -> void:
	set_name("mp_connection")


func _ready() -> void:
	
	GDLogger.log_info_v("MPConnection::_ready()")
	
	_transfer_layer = WebSocketClient.new()
	
	# create websocket client
	_transfer_layer.connect_to_url(
		_construct_server_url(),
		PoolStringArray(),
		true # gd_mp_api
	)
	
	# connect base event signals
	_transfer_layer.connect("connection_failed", self, "_connection_failed")
	_transfer_layer.connect("connection_succeeded", self, "_connection_succeeded")
	
	get_tree().set_network_peer(_transfer_layer)
	
	GDLogger.log_info_v("MPConnection: Making game server connection")



func _connection_failed() -> void:
	
	GDLogger.log_error_v("MPConnection: failed to connect to server")


func _connection_succeeded() -> void:
	
	GDLogger.log_info_v("MPConnection: connected to game server")


func set_address(address: String, port: int, secure := 0) -> void:
	_server_address.ip = address
	_server_address.port = port
	_server_address.secure = secure
