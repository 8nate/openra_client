#
# Copyright (c) 2025 OpenRA Project
#
# -- mp_manager.gd
#


extends Node

var http_obj: HTTPRequest

const INFO_SERVER_PORT = 6128


signal local_sync_completed()
signal connection_success()


func _get_info_server_addr(ip_addr: String) -> String:
	return "http://%s:%d" % [ip_addr, INFO_SERVER_PORT]


func _ready() -> void:
	
	http_obj = HTTPRequest.new()
	
	add_child(http_obj)



func local_sync_from_host(ip_addr: String) -> void:
	
	var result = null
	var addr = _get_info_server_addr(ip_addr)
	
	http_obj.request(addr + '/texture_cache')
	
	result = yield(http_obj, "request_completed")
	var texture_bytes = result[3]
	HostMapSync.process_texture_cache_data(texture_bytes)
	
	#AssetSync.set_asset_bindings(asset_bind_data)
	#AssetSync.load_server_assets(http_obj)
	
	
	http_obj.request(addr + '/map_layout')
	
	result = yield(http_obj, "request_completed")
	var map_bytes = result[3]
	var map_str = map_bytes.get_string_from_ascii()
	var map_data = str2var(map_str)
	HostMapSync.process_layout_pack_data(map_data)
	
	yield(get_tree(), "idle_frame")
	
	emit_signal("local_sync_completed")


func connect_to_server(ip_addr: String, port: int) -> void:
	
	var mp_conn = MPConnection.new()
	mp_conn.set_address(ip_addr, port)
	Global.mp_connection = mp_conn
	mp_conn.connect("mp_connected", self, "_mp_conn_connected")
	get_tree().get_root().add_child(mp_conn)


func _mp_conn_connected() -> void:
	emit_signal("connection_success")


func is_multiplayer_active() -> bool:
	
	if not is_instance_valid(Global.mp_connection):
		return false
	
	return Global.mp_connection.is_transfer_layer_active()



func send_user_info(display_name: String) -> void:
	Global.mp_connection.send_user_info({"display_name": display_name})
