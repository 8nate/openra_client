#
# Copyright (c) 2025 OpenRA Project
#
# -- gd_math.gd
#


class_name GDMath
extends Reference



static func rand_sign() -> int:
	if randi() % 2:
		return -1
	else:
		return 1

static func rand_sign_vec2() -> Vector2:
	return Vector2(rand_sign(), rand_sign())


static func rand_gen_point_in_circle(radius: float) -> Vector2:
	var r = radius * sqrt(randf())
	var th = randf() * 2 * PI
	return rand_sign_vec2() * Vector2(r * cos(th), r * sin(th))
