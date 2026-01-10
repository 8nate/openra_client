#
# Copyright (c) 2025 OpenRA Project
#
# -- quit_menu.gd
#


extends Panel


func _on_exit_button_pressed() -> void:
	if MpManager.is_multiplayer_active():
		MpManager.disconnect_from_server()
		hide()


func _on_cancel_button_pressed() -> void:
	hide()
