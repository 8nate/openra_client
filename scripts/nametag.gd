#
# Copyright (c) 2025 OpenRA Project
#
# -- nametag.gd
#


extends Node2D


var display_name = "Player"

var _follow_node: WPlayer

func set_follow_node(node: WPlayer) -> void:
	_follow_node = node

func set_display_name(text: String) -> void:
	$label.text = text
	display_name = text


func _process(_delta: float) -> void:
	if is_instance_valid(_follow_node):
		position = _follow_node.position
