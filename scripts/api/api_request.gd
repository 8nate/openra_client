#
# Copyright (c) 2025 OpenRA Project
#
# -- api_request.gd
#


class_name APIRequest
extends HTTPRequest


const _api_address := "http://10.0.0.252:6100"


func make_api_call(path: String):
	request(_api_address + '/' + path)
	return yield(self, "request_completed")
