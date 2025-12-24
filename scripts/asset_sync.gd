#
# Copyright (c) 2025 OpenRA Project
#
# -- asset_sync.gd
#


extends Node


var _bindings := { }


signal load_step(progress)
signal load_complete()


func load_server_assets(http_obj: HTTPRequest) -> void:
	emit_signal("load_step", 0)
	
	var i = 1
	var step_top = _bindings.size()
	for id in _bindings:
		var path = _bindings[id]
		if path.ends_with(".tscn"):
			GDLogger.log_info_v("(AssetSync) Loading prefab: %s" % path)
			PrefabLoader.load_prefab(path)
		else:
			GDLogger.log_info_v("(AssetSync) Loading asset: %s" % path)
			AssetLoader.load(path)
		
		var prog = float(i) / step_top * 100
		emit_signal("load_step", prog)
		i += 1
	
	emit_signal("load_complete")



func set_asset_bindings(binds: Dictionary) -> void:
	_bindings = binds
