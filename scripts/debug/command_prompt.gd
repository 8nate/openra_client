#
# Copyright (c) 2025 OpenRA Project
#
# -- command_prompt.gd
#


extends Control



func _physics_process(delta: float) -> void:
	if not OS.is_debug_build():
		return
	
	if Input.is_action_just_pressed("_dbg_command_prompt"):
		visible = !visible
		
		if visible:
			yield(get_tree(), "idle_frame")
			$v_box_container/line_edit.grab_focus()
		else:
			$v_box_container/line_edit.release_focus()
			$v_box_container/line_edit.clear()
	
	if Input.is_action_just_pressed("ui_cancel") and visible:
		visible = false




func _on_line_edit_text_entered(new_text: String) -> void:
	$"%term".text += '\n' + new_text
	var text = new_text.strip_edges()
	$v_box_container/line_edit.clear()
	
	if not text.empty():
		var ret = EngineShell.run_command(text)
		$"%term".text += "\n--> " + str(ret)
