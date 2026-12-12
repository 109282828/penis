extends CharacterBody3D

var speed = 0.0
var max_speed = 40.0
var acceleration = 20.0
var steering = 2.0
var is_occupied = false
var hit_cooldown = 0.0

func _physics_process(delta):
	if hit_cooldown > 0:
		hit_cooldown -= delta
		
	if is_occupied:
		var input_forward = Input.get_axis("move_backward", "move_forward")
		var input_steer = Input.get_axis("move_left", "move_right")
		
		if input_forward != 0:
			speed += input_forward * acceleration * delta
			speed = clamp(speed, -max_speed/2, max_speed)
		else:
			speed = move_toward(speed, 0, acceleration * delta)
			
		if abs(speed) > 0.5:
			rotate_y(input_steer * steering * delta * (speed / max_speed))
			
		velocity = -transform.basis.z * speed
		move_and_slide()
		
		# Сбивание людей и объектов
		for i in get_slide_collision_count():
			var collision = get_slide_collision(i)
			var target = collision.get_collider()
			
			if target and hit_cooldown <= 0:
				# Если сбили человека
				if target.has_method("take_damage"):
					target.take_damage(100, -transform.basis.z * 20) # Передаем силу отлета
					hit_cooldown = 1.0 # Чтобы не сбить его 10 раз за секунду
				# Если сбили знак/светофор
				elif target.name == "Sign" or target.name == "TrafficLight":
					target.queue_free()
					hit_cooldown = 1.0
