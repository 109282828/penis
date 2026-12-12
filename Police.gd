extends CharacterBody3D

var target: Node3D
var speed = 15.0
var is_chasing = false

func _physics_process(delta):
	if is_chasing and target:
		var direction = (target.global_position - global_position).normalized()
		velocity = direction * speed
		move_and_slide()
		look_at(target.global_position, Vector3.UP)
		rotate_y(PI) # Чтобы модель смотрела вперед
		
		# Если догнали — арест
		if global_position.distance_to(target.global_position) < 3.0:
			if target.has_method("go_to_jail"):
				target.go_to_jail()
				is_chasing = false
