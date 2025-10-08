#
# Copyright (c) 2025 OpenRA Project
#
# -- mp_connection.gd
#


class_name MPConnection

extends Node


var _transfer_layer: WebSocketClient
var _transfer_layer_connected: bool

var _network_id: int


var _server_address = {
	ip = "",
	port = 0,
	secure = 0
}


func get_network_id() -> int:
	return _network_id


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
	
	_transfer_layer_connected = false
	_network_id = 0
	
	GDLogger.log_error_v("MPConnection: failed to connect to server")


func _connection_succeeded() -> void:
	
	_transfer_layer_connected = true
	_network_id = get_tree().get_network_unique_id()
	
	GDLogger.log_info_v("MPConnection: connected to game server")
	
	Global.player_spawner.spawn_local_player(_network_id)


func set_address(address: String, port: int, secure := 0) -> void:
	_server_address.ip = address
	_server_address.port = port
	_server_address.secure = secure



func send_input_packet() -> void:
	var inp_packet = UserInput.get_input_packet()
	var data = inp_packet.get_packed()
	rpc_unreliable_id(1, "transfer_peer_input_packet", data)



puppet func sync_world_state(ws_data: Array) -> void:
	
	WorldSync.unpack_state_data(ws_data)
	
	# force redraw camera
	CameraHandler.follow_update()


func _physics_process(delta: float) -> void:
	
	if _transfer_layer_connected:
		
		send_input_packet()
		
		_transfer_layer.poll()
