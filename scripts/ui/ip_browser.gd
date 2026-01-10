#
# Copyright (c) 2025 OpenRA Project
#
# -- ip_browser.gd
#


extends Panel



func _ready() -> void:
	$"%dummy_row".hide()
	update_browser_data()
	MpManager.sync_and_connect("10.0.0.50")

func update_browser_data() -> void:
	
	for row in $"%row_parent".get_children():
		if row.name == "dummy_row":
			continue
		row.queue_free()
	
	var req = APIRequest.new()
	add_child(req)
	
	var result = yield(req.make_api_call("server_list"), "completed")
	var json_str = result[3].get_string_from_ascii()
	var data = parse_json(json_str)
	
	if not data:
		return
	
	for row in data:
		var row_node = $"%dummy_row".duplicate()
		$"%row_parent".add_child(row_node)
		row_node.unpack_row_data(row)
		row_node.show()
		row_node.connect("pressed", self, "_on_row_pressed", [row["ip"]])


func _on_reload_button_pressed() -> void:
	update_browser_data()


func _on_row_pressed(ip: String) -> void:
	
	MpManager.sync_and_connect(ip)


func _on_direct_connect_button_pressed() -> void:
	var ip = $"%direct_connect".text
	MpManager.sync_and_connect(ip)
