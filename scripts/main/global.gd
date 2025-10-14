#
# Copyright (c) 2025 OpenRA Project
#
# -- global.gd
#

# provides access to numerous core objects
#

extends Node

var root_node: Node
var mp_connection: MPConnection # current game server connection

var map: MapGenerator

var menu_layer: CanvasLayer
var input_rect: InputRect

var camera: GameCamera

var player_spawner: PlayerSpawner


func _ready() -> void:
	
	root_node = get_node("/root/game")
	
	map = get_node("/root/game/map")
	
	menu_layer = get_node("/root/game/menu")
	input_rect = get_node("/root/game/menu/input_rect")
	
	camera = get_node("/root/game/camera")
	
	player_spawner = get_node("/root/game/player_spawner")
