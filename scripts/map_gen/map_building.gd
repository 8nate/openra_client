#
# Copyright (c) 2025 OpenRA Project
#
# -- map_building.gd
#


class_name _MapBuilding

extends Node2D


var floor_texture: String
var walls_texture: String
var roof_texture: String

var _floor_renderer = Sprite.new()
var _walls_renderer = Sprite.new()
var _roof_renderer = Sprite.new()

var _roof_area = Area2D.new()
var _roof_area_polygon = CollisionPolygon2D.new()
var _roof_tween = Tween.new()

var roof_polygon_data = null
var window_data = []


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
	add_child(_roof_tween)
	
	_roof_area.connect("area_entered", self, "_building_entered")
	_roof_area.connect("area_exited", self, "_building_exited")
	
	if roof_polygon_data:
		_roof_area_polygon.polygon = roof_polygon_data
	
	_roof_area.add_child(_roof_area_polygon)


func get_roof_area() -> Area2D:
	return _roof_area


func _building_entered(area: Area2D) -> void:
	if area.is_in_group("__roof_detect"):
		_roof_tween.interpolate_property(_roof_renderer, "modulate", Color.white, Color.transparent, 0.08, Tween.TRANS_CUBIC, Tween.EASE_OUT)
		_roof_tween.start()

func _building_exited(area: Area2D) -> void:
	if area.is_in_group("__roof_detect"):
		_roof_tween.interpolate_property(_roof_renderer, "modulate", Color.transparent, Color.white, 0.08, Tween.TRANS_CUBIC, Tween.EASE_OUT)
		_roof_tween.start()
