#
# Copyright (c) 2025 OpenRA Project
#
# -- engine_shell.gd
#


extends Node



func run_command(command: String):
	var sc = GDScript.new()
	var ref = Reference.new()
	sc.set_source_code("func eval(): return " + command)
	var err = sc.reload()
	if err == OK:
		ref.set_script(sc)
		var ret = ref.eval()
		return str(ret)
	
	return err
