#
# Copyright (c) 2025 OpenRA Project
#
# -- dbg_asset_load_progress.gd
#


extends Panel


func _ready() -> void:
	AssetLoader.connect("load_step", self, "_load_step")
	AssetLoader.connect("load_complete", self, "_load_complete")



func _load_step(progress: int) -> void:
	print(progress)

func _load_complete() -> void:
	print("Loading complete")
