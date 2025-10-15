#
# Copyright (c) 2025 OpenRA Project
#
# -- dbg_menu_base.gd
#



class_name DebugMenu_Base
tool
extends Panel


var _name_label = Label.new()


func _ready() -> void:
	rect_size = Vector2(200, 100)
	add_child(_name_label)
	_name_label.autowrap = true
