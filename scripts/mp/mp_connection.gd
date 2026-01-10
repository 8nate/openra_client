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

var _transfer_stats = {
	ping_ms = 0
}


signal mp_connected()
signal mp_disconnected()
signal sync_frame()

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
	
	# create latency calc timer
	var timer = Timer.new()
	timer.wait_time = 0.5
	timer.autostart = true
	timer.connect("timeout", self, "_latency_calc_timeout")
	add_child(timer)
	
	GDLogger.log_info_v("MPConnection: Making game server connection")


func disconnect_from_host() -> void:
	_transfer_layer.disconnect_from_host()
	get_tree().set_network_peer(null)

func set_address(address: String, port: int, secure := 0) -> void:
	_server_address.ip = address
	_server_address.port = port
	_server_address.secure = secure


func is_transfer_layer_active() -> bool:
	return _transfer_layer_connected


func _latency_calc_timeout() -> void:
	if _transfer_layer_connected:
		rpc_id(1, "calculate_packet_latency", OS.get_system_time_msecs())


func _connection_failed() -> void:
	
	_transfer_layer_connected = false
	_network_id = 0
	
	GDLogger.log_error_v("MPConnection: failed to connect to server")
	
	emit_signal("mp_disconnected")


func _connection_succeeded() -> void:
	
	GDLogger.log_info_v("MPConnection: connected to game server")
	
	_transfer_layer_connected = true
	_network_id = get_tree().get_network_unique_id()
	Global.player_spawner.spawn_local_player(_network_id)
	
	send_loadout_info(["ak47", "tu90", "imp", "frag"])
	
	emit_signal("mp_connected")


func send_user_info(user_info: Dictionary) -> void:
	rpc_id(1, "transfer_peer_user_info", user_info)


func send_loadout_info(loadout: PoolStringArray) -> void:
	rpc_id(1, "transfer_peer_loadout_info", loadout)


func send_input_packet() -> void:
	var inp_packet = UserInput.get_input_packet()
	var data = inp_packet.get_packed()
	rpc_unreliable_id(1, "transfer_peer_input_packet", data)
	UserInput.frame_reset()


puppet func update_global_clock(global_clock: int, transfer_ts: int) -> void:
	WorldSync.sync_global_clock(global_clock, transfer_ts)

puppet func update_packet_latency(transfer_ts: int) -> void:
	WorldSync.calculate_packet_latency(transfer_ts)
	_transfer_stats.ping_ms = OS.get_system_time_msecs() - transfer_ts

puppet func set_peer_mirror_data(mirror_data: Dictionary) -> void:
	PeerMirror.update_mirror_data(mirror_data)
	Global.update_nametags()

puppet func set_door_bindings(bind_data: Dictionary) -> void:
	EnvironmentSync.bind_door_objects(bind_data)


puppet func sync_world_state(ws_data: Array) -> void:
	WorldSync.unpack_state_data(ws_data)
	emit_signal("sync_frame")


puppet func sync_environment_state(env_data: Dictionary) -> void:
	EnvironmentSync.unpack_state_data(env_data)


puppet func sync_item_states(item_data: Dictionary) -> void:
	for id in item_data:
		Global.create_interact_item_instance(id, item_data[id].item_id, item_data[id].position)


puppet func update_hud_status_label(status_text: String) -> void:
	Global.game_hud.update_status_label(status_text)


var _delta_tick = 0.0
const _delta_tick_max = 1.0 / 60.0

func _physics_process(delta: float) -> void:
	
	if _transfer_layer_connected:
		_transfer_layer.poll()
		
		rpc_id(1, "calculate_clock_diff", OS.get_system_time_msecs())
		
		WorldSync.interpolate(delta)
		
		# force redraw camera
		CameraHandler.follow_update()
		
		_delta_tick += delta
		
		if _delta_tick > _delta_tick_max:
			send_input_packet()
			_delta_tick = 0.0
	
	
	if Input.is_action_just_pressed("debug_spawn_bot"):
		rpc_id(1, "debug_spawn_bot")
