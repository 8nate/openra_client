#
# Copyright (c) 2025 OpenRA Project
#
# -- game.gd
#


extends Node


var _mp_connection: MPConnection


func _ready() -> void:
	
	# Must add singleton to active tree for node access
	add_child(APIInterface)
	
	GDLogger.log_info_v("(Game) Game::_ready()")
	
	AssetLoader.preload() # preload core assets
	yield(get_tree(), "idle_frame") # wait until scene tree is done being setup
	
	WeaponDefHandler.load_files()
	yield(get_tree(), "idle_frame")
	
	# Attach viewport controller to primary camera
	Global.camera.set_viewport_controller("/root/game/viewport_controller")


func _physics_process(_delta: float) -> void:
	
	if Input.is_action_just_pressed("window_fullscreen"):
		OS.window_fullscreen = !OS.window_fullscreen
	
	if Input.is_action_just_pressed("ui_cancel"):
		
		if MpManager.is_multiplayer_active():
			Global.quit_menu.visible = !Global.quit_menu.visible
			UserInput.disabled = Global.quit_menu.visible
