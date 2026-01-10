#
# Copyright (c) 2025 OpenRA Project
#
# -- mp_sync_effects.gd
#


extends Node


const DELETE_WPC = 0

const FIRE_WEAPON = 1
const PLAYER_HIT = 2
const PLAYER_DISABLE = 3
const PLAYER_ENABLE = 4

const BULLET_COLLIDE = 5

const INTERACT_ITEM_SPAWN = 6
const INTERACT_ITEM_DESPAWN = 7
const INTERACT_HUD_POPUP = 8


func _ready() -> void:
	WorldSync.connect("process_sync_effect", self, "_process_effect")


func _process_effect(type: int, peer_id: int, data: Dictionary):
	
	var player = null
	
	if peer_id != -1:
		player = Global.player_spawner.get_local_player(peer_id)
	
	match type:
		DELETE_WPC:
			var id = data.get("peer_id")
			var obj = Global.player_spawner.get_local_player(id)
			obj.queue_free() # TODO: implement delete method in player_spawner
		
		FIRE_WEAPON:
			player.weapon_recoil_animation()
			player.muzzle_flash()
			player.play_weapon_sound()
		
		PLAYER_HIT:
			var damage = data.get("damage", 0)
			var hit_pos = data.get("position", player.position)
			Global.create_damage_indicator(player.position, damage)
			Global.create_blood_particles(hit_pos)
			player.damage_tick()
			
			var dist = player.position.distance_to(hit_pos)
			var angle = player.position.angle_to_point(hit_pos)
			var blood_pos = player.position + Vector2(dist, 0).rotated(angle)
			Global.create_blood_splatter(blood_pos)
		
		PLAYER_DISABLE:
			player.disable()
		
		PLAYER_ENABLE:
			player.enable()
		
		BULLET_COLLIDE:
			if data.pos != Vector2.ZERO:
				Global.create_impact_particles(data.pos)
				var bul_id = data.id
				var bullet = Global.bullet_spawner.get_bullet(bul_id)
				if is_instance_valid(bullet):
					bullet.collided = true
		
		INTERACT_ITEM_SPAWN:
			Global.create_interact_item_instance(data.id, data.item_id, data.position)
		
		INTERACT_ITEM_DESPAWN:
			Global.delete_interact_item(data.id)
		
		INTERACT_HUD_POPUP:
			
			if peer_id != Global.mp_connection.get_network_id():
				return
			
			if not data.visible:
				Global.interact_dialog.hide()
				return
				
			Global.interact_dialog.update_text(data.title, data.label)
