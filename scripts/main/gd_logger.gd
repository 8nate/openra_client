#
# Copyright (c) 2025 OpenRA Project
#
# -- gd_logger.gd
#



extends Node


var verbose := true


const BASE_PREFIX     =  "GDLogger:: "
const INFO_PREFIX     =  "GDLogger::INFO: "
const INFO_PREFIX_V   = "(V) GDLogger::INFO: "
const ERROR_PREFIX    = "GDLogger::ERROR: "
const ERROR_PREFIX_V  = "(V) GDLogger::ERROR: "


var _print_stack_on_error := false # if true the logger will print the stack trace on errors


func _init() -> void:
	log_info("Log instance created")
	log_info_v("Using verbose mode")


func _is_verbose() -> bool:
	return verbose or OS.is_stdout_verbose()


# pushes error to debugger as well as general stdout
func _push_error(prefix: String, format: String, varargs: Array) -> void:
	
	push_error(prefix + (format % varargs)) # debugger
	print(prefix + (format % varargs))
	
	if _print_stack_on_error:
		print_stack()



func _push_info(prefix: String, format: String, varargs: Array) -> void:
	print(prefix + (format % varargs))



# Used for basic info logging
func log_info(format: String, varargs: Array = []) -> void:
	_push_info(INFO_PREFIX, format, varargs)


# Same thing as log_info() but only logs if verbose
func log_info_v(format: String, varargs: Array = []) -> void:
	if not _is_verbose():
		return
	_push_info(INFO_PREFIX_V, format, varargs)


# Pushes error to debugger and stdout 
func log_error(format: String, varargs: Array = []) -> void:
	_push_error(ERROR_PREFIX, format, varargs)


# Same thing as log_error() but only logs if verbose
func log_error_v(format: String, varargs: Array = []) -> void:
	if not _is_verbose():
		return
	
	_push_error(ERROR_PREFIX_V, format, varargs)
