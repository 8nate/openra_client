#
# Copyright (c) 2025 OpenRA Project
#
# -- game_hud.gd
#


class_name GameHUD
extends Control



func update_status_label(text: String) -> void:
	$status_label.text = text
