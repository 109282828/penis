extends CharacterBody3D

var speed = 0.0
var max_speed = 40.0
var acceleration = 20.0
var steering = 2.0
var is_occupied = false
var hit_cooldown = 0.0

func _ready():
	# Ищем дверь внутри модели машины и скрываем её (типа закрыта)
	# В Godot 3D-модели дверь обычно называется "Door" или "door_left"
	var door = find_child("Door", true, false)
	if door:
		door.visible = true # По умолчанию видима
	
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
		
		# Проверка столкновений (сбивание NPC и знаков)
		for i in get_slide_collision_count():
			var collision = get_slide_collision(i)
			var target = collision.get_collider()
			
			if target and hit_cooldown <= 0:
				# Если сбили человека (у него есть скрипт NPC)
				if target.has_method("take_damage"):
					target.take_damage(100, -transform.basis.z * 30) # Отлетает
					hit_cooldown = 0.5
					# Оставляем вмятину на машине
					add_dent(collision.get_position())
				# Если сбили знак или светофор
				elif target.name == "Sign" or target.name == "TrafficLight":
					target.queue_free() # Ломаем знак
					add_dent(collision.get_position())

func add_dent(pos):
	# Спавним черный куб (вмятину) на месте удара
	var dent = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(0.2, 0.2, 0.2)
	dent.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.1, 0.1, 0.1) # Темный цвет
	dent.material_override = mat
	add_child(dent)
	dent.global_position = pos
	print("Машина получила вмятину!")
