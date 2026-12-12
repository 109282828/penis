extends Node3D

var target: Node3D
var speed = 15.0

func _process(delta):
	if target:
		# Летим за игроком на высоте 15 метров
		var target_pos = target.global_position + Vector3(0, 15, 0)
		var dir = (target_pos - global_position).normalized()
		global_position += dir * speed * delta
		look_at(target.global_position, Vector3.UP)
