#
# Copyright (c) 2025 OpenRA Project
#
# -- main_menu.gd
#


extends Control


func _ready() -> void:
	UserInput.disabled = true


const DEBUG_SERVER_ADDR = "10.0.0.252"
#const DEBUG_SERVER_ADDR = "173.32.31.219"

func _on_button_pressed() -> void:
	MpManager.local_sync_from_host(DEBUG_SERVER_ADDR)
	yield(MpManager, "local_sync_completed")
	MpManager.connect_to_server(DEBUG_SERVER_ADDR, 4200)
	Global.camera.current = true
	yield(MpManager, "connection_success")
	MpManager.send_user_info($line_edit.text)
	hide()
	UserInput.disabled = false
