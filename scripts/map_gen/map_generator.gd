#
# Copyright (c) 2025 OpenRA Project
#
# -- map_generator.gd
#


class_name MapGenerator
extends Node2D


var _static_obj_parent: Node2D
var _building_parent: Node2D
var _local_scene_parent: Node2D


const GRID_SCENE = preload("res://layouts/map/scalable_grid.tscn")


func _ready() -> void:
	
	_static_obj_parent = Node2D.new()
	_static_obj_parent.name = "static"
	add_child(_static_obj_parent)
	
	_building_parent = Node2D.new()
	_building_parent.name = "buildings"
	add_child(_building_parent)
	
	_local_scene_parent = Node2D.new()
	_local_scene_parent.name = "local"
	add_child(_local_scene_parent)


func _generate_static(static_obj_data: Dictionary) -> void:
	for obj_data in static_obj_data.values():
		var obj = MapStaticObject.new()
		obj.position = obj_data.get("position", Vector2.ZERO)
		obj.scale = obj_data.get("scale", Vector2.ONE)
		obj.rotation = obj_data.get("rotation", 0.0)
		obj.texture_path = obj_data.get("texture", "")
		_static_obj_parent.add_child(obj)


func _generate_buildings(building_data: Dictionary) -> void:
	for obj_data in building_data.values():
		var obj = MapBuilding.new()
		obj.position = obj_data.get("position", Vector2.ZERO)
		obj.scale = obj_data.get("scale", Vector2.ONE)
		obj.rotation = obj_data.get("rotation", 0.0)
		obj.floor_texture = obj_data.get("floor_texture", "")
		obj.walls_texture = obj_data.get("walls_texture", "")
		obj.roof_texture = obj_data.get("roof_texture", "")
		obj.roof_polygon_data = obj_data.get("roof_area_polygon", [])
		obj.window_data = obj_data.get("windows", [])
		_building_parent.add_child(obj)
		
		if obj_data.get("prefabs"):
			for path in obj_data.prefabs:
				var prefab = obj_data.prefabs[path]
				var local_path = prefab.get("local_path")
				
				if not local_path:
					continue
				
				var res = AssetLoader.get_resource(local_path)
				if res is PackedScene:
					var inst = res.instance()
					inst.name = path
					inst.position = prefab.get("position", Vector2.ZERO)
					inst.scale = prefab.get("scale", Vector2.ONE)
					inst.rotation = prefab.get("rotation", 0.0)
					obj.add_child(inst)


func _generate_prefabs(prefab_data: Dictionary) -> void:
	for path in prefab_data:
		var prefab = prefab_data[path]
		var local_path = prefab.get("local_path")
		
		if not local_path:
			continue
		
		var res = AssetLoader.get_resource(local_path)
		if res is PackedScene:
			var inst = res.instance()
			inst.name = path
			inst.position = prefab.get("position", Vector2.ZERO)
			inst.scale = prefab.get("scale", Vector2.ONE)
			inst.rotation = prefab.get("rotation", 0.0)
			_local_scene_parent.add_child(inst)


func generate(data: Dictionary) -> void:
	
	if data.has("ground_color"):
		var gc = data.ground_color
		if typeof(gc) == TYPE_COLOR:
			VisualServer.set_default_clear_color(gc)
	
	if data.has("grid_size") and data.grid_size > Vector2(8,8):
		var grid = GRID_SCENE.instance()
		add_child(grid)
		move_child(grid, 0)
		grid.generate(data.grid_size.x, data.grid_size.y)
	
	if data.has("static"):
		_generate_static(data.static)
	
	if data.has("buildings"):
		_generate_buildings(data.buildings)
	
	print(data["local"])
	
	if data.has("local"):
		_generate_prefabs(data.local)
