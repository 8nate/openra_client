#
# Copyright (c) 2025 OpenRA Project
#
# -- asset_sync.gd
#


extends Node


signal load_step(progress)
signal load_complete()


func load_server_assets(paths: PoolStringArray) -> void:
	emit_signal("load_step", 0)
	
	var i = 1
	var step_top = paths.size()
	for path in paths:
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
