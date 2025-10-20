#
# Copyright (c) 2025 OpenRA Project
#
# -- game.gd
#


extends Node


var _mp_connection: MPConnection


func _init() -> void:
	pass


func _ready() -> void:
	
	add_child(APIInterface)
	
	GDLogger.log_info_v("Game::_ready()")
	
	AssetLoader.preload() # preload core assets
	
	yield(get_tree(), "idle_frame") # wait until scene tree is done being setup
	
	# Attach viewport controller to primary camera
	Global.camera.set_viewport_controller("/root/game/viewport_controller")
	Global.camera.current = true
	
	var http = HTTPRequest.new()
	add_child(http)
	
	# Request map asset list
	http.request("http://127.0.0.1:8080/asset_list")
	
	var result = yield(http, "request_completed")
	var res_bytes = result[3]
	var res_str = res_bytes.get_string_from_ascii()
	var res_data = str2var(res_str)
	AssetSync.load_server_assets(res_data)
	
	# Request map layout
	http.request("http://127.0.0.1:8080/map_layout")
	
	result = yield(http, "request_completed")
	var map_bytes = result[3]
	var map_str = map_bytes.get_string_from_ascii()
	var map_data = str2var(map_str)
	Global.map.generate(map_data)
	
	yield(get_tree(), "idle_frame")
	
	connect_to_server("127.0.0.1", 4200)


func _physics_process(_delta: float) -> void:
	
	if Input.is_action_just_pressed("window_fullscreen"):
		OS.window_fullscreen = !OS.window_fullscreen


func connect_to_server(address: String, port: int) -> void:
	
	_mp_connection = MPConnection.new()
	_mp_connection.set_address(address, port)
	get_tree().get_root().add_child(_mp_connection)
	Global.mp_connection = _mp_connection
