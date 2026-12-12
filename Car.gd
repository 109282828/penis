extends CharacterBody3D

var speed = 0.0
var max_speed = 50.0 # Увеличили максимальную скорость до 180 км/ч
var acceleration = 20.0
var steering = 2.0
var is_occupied = false

func _physics_process(delta):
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
