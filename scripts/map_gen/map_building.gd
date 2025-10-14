#
# Copyright (c) 2025 OpenRA Project
#
# -- map_building.gd
#


class_name MapBuilding

extends Node2D


var floor_texture: String
var walls_texture: String
var roof_texture: String

var _floor_renderer = Sprite.new()
var _walls_renderer = Sprite.new()
var _roof_renderer = Sprite.new()

var _roof_area = Area2D.new()
var _roof_area_polygon = CollisionPolygon2D.new()

var roof_polygon_data = null
var window_data = []


const WINDOW_AREA_SCENE = preload("res://layouts/map/window_area.tscn")



func _set_renderer_texture(texture_path: String, renderer: Sprite) -> void:
	if not texture_path:
		return
	
	var res = AssetLoader.get_resource(texture_path)
	renderer.texture = res


func _ready() -> void:
	
	add_child(_floor_renderer)
	add_child(_walls_renderer)
	add_child(_roof_renderer)
	
	_set_renderer_texture(floor_texture, _floor_renderer)
	_set_renderer_texture(walls_texture, _walls_renderer)
	_set_renderer_texture(roof_texture, _roof_renderer)
	
	_roof_renderer.z_index = 1
	
	add_child(_roof_area)
	
	_roof_area.connect("area_entered", self, "_building_entered")
	_roof_area.connect("area_exited", self, "_building_exited")
	
	if roof_polygon_data:
		_roof_area_polygon.polygon = roof_polygon_data
	
	_roof_area.add_child(_roof_area_polygon)
	
	if window_data:
		for data in window_data:
			var inst = WINDOW_AREA_SCENE.instance()
			inst.position = data.get("position", Vector2.ZERO)
			inst.rotation = data.get("rotation", Vector2.ZERO)
			_roof_area.add_child(inst)


func _building_entered(area: Area2D) -> void:
	if area.is_in_group("__roof_detect"):
		_roof_renderer.hide()

func _building_exited(area: Area2D) -> void:
	if area.is_in_group("__roof_detect"):
		_roof_renderer.show()
