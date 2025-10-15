#
# Copyright (c) 2025 OpenRA Project
#
# -- door.gd
#


extends Sprite


const DOOR_AREA_EXTENTS = Vector2(110, 80)


func _ready() -> void:
	if get_parent() is MapBuilding:
		var area = get_parent().get_roof_area()
		var col = CollisionShape2D.new()
		var col_shape = RectangleShape2D.new()
		col_shape.extents = DOOR_AREA_EXTENTS
		col.shape = col_shape
		col.position = position
		col.rotation = rotation
		col.scale = scale
		area.add_child(col)
