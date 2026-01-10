#
# Copyright (c) 2025 OpenRA Project
#
# -- pinger.gd
#


class_name Pinger
extends Timer

var host: String
var port: int

var _tcp: StreamPeerTCP

var _start_ts: int
var result_ms: int

signal ping_completed(success)

func _init(p_host: String = "", p_port: int = 0) -> void:
	host = p_host
	port = p_port
	connect("timeout", self, "_timeout")
	wait_time = 3

func start(time_sec: float = -1) -> void:
	_tcp = StreamPeerTCP.new()
	var err = _tcp.connect_to_host(host, port)
	
	print("started")
	
	if err != OK:
		printerr("Ping failed: %s:%d" % [host, port])
		return
	
	_start_ts = OS.get_ticks_msec()
	.start()

func _process(delta: float) -> void:
	if not is_stopped():
		match _tcp.get_status():
			StreamPeerTCP.STATUS_CONNECTED:
				_finalize(true)
			StreamPeerTCP.STATUS_ERROR:
				_finalize(false)


func _finalize(result: bool) -> void:
	result_ms = OS.get_ticks_msec() - _start_ts
	_tcp.disconnect_from_host()
	emit_signal("ping_completed", result)

func _timeout() -> void:
	if _tcp.get_status() == StreamPeerTCP.STATUS_CONNECTED:
		_finalize(true)
	else:
		_finalize(false)
