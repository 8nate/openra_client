#
# Copyright (c) 2025 OpenRA Project
#
# -- int_door.gd
#


extends Node2D

onready var tween = $Tween

enum DoorState {
	CLOSED,
	OPEN_IN,
	OPEN_OUT
}

var _state = DoorState.CLOSED


func change_state(new_state: int) -> void:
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
