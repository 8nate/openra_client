#
# Copyright (c) 2025 OpenRA Project
#
# -- interact_dialog.gd
#


class_name InteractDialog
extends Control


func _ready() -> void:
	hide()

func update_text(title: String, label: String) -> void:
	$title.text = title
	$label.text = label
	show()

func hide() -> void:
	$title.text = ""
	$label.text = ""
	.hide()
