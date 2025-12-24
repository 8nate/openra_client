#
# Copyright (c) 2025 OpenRA Project
#
# -- int_door.gd
#


extends Node2D

onready var tween = $tween

enum DoorState {
	CLOSED,
	OPEN_IN,
	OPEN_OUT
}

const DOOR_AREA_EXTENTS = Vector2(80, 115)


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



var _state = DoorState.CLOSED

func set_state(new_state: int) -> void:
	var new_value = 0.0
	
	match new_state:
		DoorState.CLOSED:
			new_value = 0.0
		
		DoorState.OPEN_IN:
			new_value = 90.0
		
		DoorState.OPEN_OUT:
			new_value = -90.0
	
	tween.interpolate_property($door, "rotation_degrees", $door.rotation_degrees, new_value, 0.08, Tween.TRANS_CUBIC, Tween.EASE_OUT)
	tween.start()
	
	_state = new_state
