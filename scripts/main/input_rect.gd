#
# Copyright (c) 2025 OpenRA Project
#
# -- input_rect.gd
#


class_name InputRect
extends Control

var center: Vector2

func _physics_process(delta: float) -> void:
	center = rect_size / 2
