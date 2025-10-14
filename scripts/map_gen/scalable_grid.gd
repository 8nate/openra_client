#
# Copyright (c) 2025 OpenRA Project
#
# -- scalable_grid.gd
#


extends Sprite



func generate(rect_width: int, rect_height: int) -> void:
	region_rect.size = Vector2(rect_width, rect_height)

