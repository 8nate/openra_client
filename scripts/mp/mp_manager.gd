#
# Copyright (c) 2025 OpenRA Project
#
# -- mp_manager.gd
#


extends Node

var _texture_http_obj: HTTPRequest
var _map_http_obj: HTTPRequest

const INFO_SERVER_PORT = 6128

signal local_sync_completed()
signal connection_success()


func _ready() -> void:
	
	_texture_http_obj = HTTPRequest.new()
	_map_http_obj = HTTPRequest.new()
	
	add_child(_texture_http_obj)
	add_child(_map_http_obj)


func sync_and_connect(ip_addr: String) -> void:
	
	var test_ping = Pinger.new(ip_addr, 4200)
	add_child(test_ping)
	test_ping.start()
	
	var result = yield(test_ping, "ping_completed")
	test_ping.queue_free()
	if not result:
		return
	
	local_sync_from_host(ip_addr)
	yield(self, "local_sync_completed")
	
	connect_to_server(ip_addr, 4200)
	yield(self, "connection_success")
	
	Global.camera.current = true
	UserInput.disabled = false
	Global.hide_ui()


func _get_info_server_addr(ip_addr: String) -> String:
	return "http://%s:%d" % [ip_addr, INFO_SERVER_PORT]


func local_sync_from_host(ip_addr: String) -> void:
	
	var result = null
	var addr = _get_info_server_addr(ip_addr)
	
	_texture_http_obj.request(addr + '/texture_cache')
	
	result = yield(_texture_http_obj, "request_completed")
	var texture_bytes = result[3]
	
	if not texture_bytes:
		printerr("No data supplied for texture extraction")
		return
	
	HostMapSync.process_texture_cache_data(texture_bytes)
	
	_map_http_obj.request(addr + '/map_layout')
	
	result = yield(_map_http_obj, "request_completed")
	var map_bytes = result[3]
	var map_str = map_bytes.get_string_from_ascii()
	var map_data = str2var(map_str)
	
	if not map_data:
		printerr("No data supplied for map generation")
		return
	
	Global.create_map_instance()
	HostMapSync.process_layout_pack_data(map_data)
	
	yield(get_tree(), "idle_frame")
	emit_signal("local_sync_completed")


func connect_to_server(ip_addr: String, port: int) -> void:
	
	if is_instance_valid(Global.mp_connection):
		return
	
	var mp_conn = MPConnection.new()
	mp_conn.set_address(ip_addr, port)
	Global.mp_connection = mp_conn
	mp_conn.connect("mp_connected", self, "_mp_conn_connected")
	get_tree().get_root().add_child(mp_conn)


func disconnect_from_server() -> void:
	
	if is_multiplayer_active():
		Global.mp_connection.disconnect_from_host()
		Global.mp_connection.queue_free()
		Global.mp_connection = null
	
	yield(get_tree(), "idle_frame")
	
	Global.bullet_spawner.clear_instances()
	Global.player_spawner.clear_instances()
	Global.clear_map_instance()
	Global.clear_items()
	Global.clear_nametags()
	Global.show_ui()


func _mp_conn_connected() -> void:
	emit_signal("connection_success")


func is_multiplayer_active() -> bool:
	
	if not is_instance_valid(Global.mp_connection):
		return false
	
	return Global.mp_connection.is_transfer_layer_active()



func send_user_info(display_name: String) -> void:
	Global.mp_connection.send_user_info({"display_name": display_name})
