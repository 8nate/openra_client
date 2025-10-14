#
# Copyright (c) 2025 OpenRA Project
#
# -- <script>.gd
#

tool
class_name DebugPolygon
extends CollisionPolygon2D


func _get_property_list():
	var props = []
	props.append(
		{
			"name": "Copy Polygon Data",
			"type": TYPE_INT,
			"usage": PROPERTY_USAGE_EDITOR
		}
	)
	
	props.append(
		{
			"name": "Paste Polygon Data",
			"type": TYPE_INT,
			"usage": PROPERTY_USAGE_EDITOR
		}
	)
	
	return props


func _set(property, value):
	if property == "Copy Polygon Data":
		_copy_polygon_to_clipboard()
		return true
	if property == "Paste Polygon Data":
		_paste_polygon_data()
		return true
	return false


func _copy_polygon_to_clipboard():
	if polygon.empty():
		print("No polygon data to copy.")
		return
	var data = []
	for point in polygon:
		data.append(Vector2(point.x, point.y))
	var text = var2str(data)
	OS.set_clipboard(text)
	print("Polygon2D data copied to clipboard:\n", text)


func _paste_polygon_data():
	var text = OS.get_clipboard()
	var data = str2var(text) as PoolVector2Array
	polygon = data
	print("Polygon2D data pasted:\n", text)
