#
# Copyright (c) 2025 OpenRA Project
#
# -- audio_handler.gd
#


extends Node



class AudioSource:
	
	extends AudioStreamPlayer2D
	
	var one_shot = false
	
	func _init() -> void:
		connect("finished", self, "_finished")
	
	func _finished() -> void:
		if one_shot:
			queue_free()
	
	func play(from_pos: float = 0.0) -> void:
		.play(from_pos)


func create_audio_source(stream_res: AudioStream, position: Vector2, one_shot: bool = true) -> AudioSource:
	
	var audio_source = AudioSource.new()
	
	audio_source.stream = stream_res
	audio_source.one_shot = one_shot
	audio_source.position = position
	
	call_deferred("add_child", audio_source)
	
	return audio_source
