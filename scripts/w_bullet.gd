#
# Copyright (c) 2025 OpenRA Project
#
# -- w_bullet.gd
#


extends WBulletLocal


var _initial_pos = Vector2.ZERO
var _disabled = false

var collided = false

func _init() -> void:
	visible = false
	_initial_pos = position


func _ready() -> void:
	$sprite.play(str(type))


func _physics_process(delta: float) -> void:
	if not visible:
		if _initial_pos != position:
			visible = true


func destroy() -> void:
	if collided:
		yield(Global.mp_connection, "sync_frame")
		queue_free()
	else:
		$animation_player.play("destroy")
