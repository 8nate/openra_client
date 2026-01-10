
extends Button

var pinger: Pinger


func _ready() -> void:
	if name != "dummy_row":
		pinger = Pinger.new()
		pinger.one_shot = true
		add_child(pinger)
		pinger.connect("ping_completed", self, "_on_ping_completed")


func unpack_row_data(data: Dictionary) -> void:
	$container/host_name.text = data.get("host_name", "")
	$container/host_region.text = data.get("host_region", "")
	$container/host_ip.text = data.get("ip", "")
	$container/map.text = data.get("host_map", "")
	$container/mode.text = data.get("host_mode", "")
	$container/players.text = "%d/%d" % [data.get("player_count", 0), data.get("player_max", 0)]
	
	pinger.host = data.get("ip", "")
	pinger.port = 4200
	pinger.start()


func _on_ping_completed(result: bool) -> void:
	pinger.stop()
	if not result:
		$container/ping.text = "OFF"
	else:
		$container/ping.text = str(pinger.result_ms) + "ms"
