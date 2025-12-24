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
var game_hud: GameHUD

var camera: GameCamera

var player_spawner: PlayerSpawner
var bullet_spawner: BulletSpawner

var nametag_container: Node


func _ready() -> void:
	
	root_node = get_node("/root/game")
	
	map = get_node("/root/game/map")
	
	menu_layer = get_node("/root/game/menu")
	input_rect = get_node("/root/game/menu/input_rect")
	game_hud   = get_node("/root/game/menu/game_hud")
	
	camera = get_node("/root/game/camera")
	
	player_spawner = get_node("/root/game/player_spawner")
	bullet_spawner = get_node("/root/game/bullet_spawner")
	
	nametag_container = get_node("/root/game/nametag_container")



func update_nametags() -> void:
	
	var nametag_list = nametag_container.get_children()
	var nametags = {}
	
	for nametag in nametag_list:
		var id = int(nametag.name)
		nametags[id] = nametag
		if PeerMirror.peer_exists(id):
			var peer = PeerMirror.get_peer(id)
			var dsp_name = peer.get_username()
			nametag.set_display_name(dsp_name)
	
	# cleanup (delete orphan tags)
	for id in nametags:
		var nt = nametags[id]
		if not PeerMirror.peer_exists(id):
			nt.queue_free()


const _dmg_indicator_scene = preload("res://layouts/effects/damage_indicator.tscn")

func create_damage_indicator(position: Vector2, value: int) -> void:
	var inst = _dmg_indicator_scene.instance()
	inst.position = position + GDMath.rand_gen_point_in_circle(32)
	inst.set_value(value)
	map.add_child(inst)
	inst.emit()

const _impact_particles_scene = preload("res://layouts/effects/impact_particles.tscn")

func create_impact_particles(position: Vector2) -> void:
	var inst = _impact_particles_scene.instance()
	inst.position = position
	map.add_child(inst)

const _blood_particles_scene = preload("res://layouts/effects/blood_particles.tscn")

func create_blood_particles(position: Vector2) -> void:
	var inst = _blood_particles_scene.instance()
	inst.position = position
	map.add_child(inst)

const _blood_splatter_scene = preload("res://layouts/effects/blood_splatter.tscn")

func create_blood_splatter(position: Vector2) -> void:
	var inst = _blood_splatter_scene.instance()
	inst.position = position
	map.add_child(inst)
