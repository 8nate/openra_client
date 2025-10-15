#
# Copyright (c) 2025 OpenRA Project
#
# -- window.gd
#


extends Sprite


const WINDOW_AREA_EXTENTS = Vector2(92, 60)


func _ready() -> void:
	if get_parent() is MapBuilding:
		var area = get_parent().get_roof_area()
		var col = CollisionShape2D.new()
		var col_shape = RectangleShape2D.new()
		col_shape.extents = WINDOW_AREA_EXTENTS
		col.shape = col_shape
		col.position = position
		col.rotation = rotation
		col.scale = scale
		area.add_child(col)
