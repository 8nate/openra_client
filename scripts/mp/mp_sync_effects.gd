#
# Copyright (c) 2025 OpenRA Project
#
# -- mp_sync_effects.gd
#


extends Node


func _ready() -> void:
	WorldSync.connect("process_sync_effect", self, "_process_effect")



func _process_effect(type: int, peer_id: int, data: Dictionary):
	pass
