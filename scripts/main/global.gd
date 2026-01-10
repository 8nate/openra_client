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
var interact_dialog: InteractDialog
var main_menu: Control
var ip_browser: Panel
var quit_menu: Panel

var camera: GameCamera

var interact_item_container: Node

var player_spawner: PlayerSpawner
var bullet_spawner: BulletSpawner

var nametag_container: Node


func _ready() -> void:
	
	root_node = get_node("/root/game")
	
	menu_layer      = get_node("/root/game/menu")
	input_rect      = get_node("/root/game/menu/input_rect")
	game_hud        = get_node("/root/game/menu/game_hud")
	interact_dialog = get_node("/root/game/menu/interact_dialog")
	main_menu       = get_node("/root/game/menu/main_menu")
	ip_browser      = get_node("/root/game/menu/ip_browser")
	quit_menu       = get_node("/root/game/menu/quit_menu")
	
	camera = get_node("/root/game/camera")
	
	interact_item_container = get_node("/root/game/interact_item_container")
	
	player_spawner = get_node("/root/game/player_spawner")
	bullet_spawner = get_node("/root/game/bullet_spawner")
	
	nametag_container = get_node("/root/game/nametag_container")



func show_ui() -> void:
	ip_browser.show()

func hide_ui() -> void:
	ip_browser.hide()
	main_menu.hide()
	quit_menu.hide()


func create_map_instance() -> MapGenerator:
	clear_map_instance()
	var map = MapGenerator.new()
	map.name = "map"
	Global.root_node.add_child(map)
	Global.root_node.move_child(map, 0)
	Global.map = map
	return map

func clear_map_instance() -> void:
	if is_instance_valid(map):
		map.queue_free()
	map = null


func update_nametags() -> void:
	
	var nametag_list = nametag_container.get_children()
	var nametags = {}
	
	for nametag in nametag_list:
		var id = int(nametag.name)
		nametags[id] = nametag
		if PeerMirror.peer_exists(id):
			var peer = PeerMirror.get_peer(id)
			var dsp_name = peer.get_display_name()
			nametag.set_display_name(dsp_name)
	
	# cleanup (delete orphan tags)
	for id in nametags:
		var nt = nametags[id]
		if not PeerMirror.peer_exists(id):
			nt.queue_free()


func clear_items() -> void:
	for item in interact_item_container.get_children():
		item.queue_free()

func clear_nametags() -> void:
	for nt in nametag_container.get_children():
		nt.queue_free()



const _interact_item_scene = preload("res://layouts/w_interact_item.tscn")

func create_interact_item_instance(id: int, item_id: String, position: Vector2) -> void:
	var inst = _interact_item_scene.instance()
	inst.name = str(id)
	inst.position = position
	inst.item_id = item_id
	interact_item_container.add_child(inst)

func delete_interact_item(id: int) -> bool:
	var found = false
	
	if interact_item_container.has_node(str(id)):
		found = true
		var node = interact_item_container.get_node(str(id))
		node.queue_free()
	
	return found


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
