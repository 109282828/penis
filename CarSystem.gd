extends CharacterBody3D

var speed = 0.0
var max_speed = 40.0
var acceleration = 20.0
var steering = 2.0
var is_occupied = false
var hit_cooldown = 0.0

var wheels = []
var windows = []

func _ready():
	# Умный поиск колес и стекол при спавне машины
	auto_detect_parts()

func auto_detect_parts():
	# Пробегаемся по всем дочерним мешам
	for child in find_children("*", "MeshInstance3D", true, false):
		var name_lower = child.name.to_lower()
		
		# Если в названии уже есть wheel или window - берем их
		if "wheel" in name_lower or "tire" in name_lower:
			wheels.append(child)
		elif "window" in name_lower or "glass" in name_lower:
			windows.append(child)
		else:
			# Если названия стандартные (Cube, Object), анализируем размеры и позицию
			if child.mesh is BoxMesh:
				var size = child.mesh.size
				# Если деталь плоская и маленькая - это стекло
				if size.y < 0.2 and size.x > 0.5:
					windows.append(child)
					child.name = "Window_" + str(windows.size())
				# Если деталь круглая (или маленькая по всем осям) и низко - колесо
				elif size.x < 1.0 and size.z < 1.0 and child.position.y < 1.0:
					wheels.append(child)
					child.name = "Wheel_" + str(wheels.size())
			elif child.mesh is CylinderMesh:
				# Если это цилиндр - 100% колесо
				wheels.append(child)
				child.name = "Wheel_" + str(wheels.size())
				
	print("Автоопределение: найдено колес - ", wheels.size(), ", стекол - ", windows.size())

func _physics_process(delta):
	if hit_cooldown > 0:
		hit_cooldown -= delta
		
	if is_occupied:
		var input_forward = Input.get_axis("move_backward", "move_forward")
		var input_steer = Input.get_axis("move_left", "move_right")
		
		var current_max_speed = max_speed
		if wheels.size() > 0 and wheels[0].get_meta("flat", false):
			current_max_speed = max_speed * 0.3
			
		if input_forward != 0:
			speed += input_forward * acceleration * delta
			speed = clamp(speed, -current_max_speed/2, current_max_speed)
		else:
			speed = move_toward(speed, 0, acceleration * delta)
			
		if abs(speed) > 0.5:
			rotate_y(input_steer * steering * delta * (speed / current_max_speed))
			
		velocity = -transform.basis.z * speed
		move_and_slide()
		
		for i in get_slide_collision_count():
			var collision = get_slide_collision(i)
			var target = collision.get_collider()
			
			if target and hit_cooldown <= 0:
				if target.has_method("take_damage"):
					target.take_damage(100, -transform.basis.z * 30)
					hit_cooldown = 0.5
					add_dent(collision.get_position())

func shoot_tire():
	if wheels.size() > 0:
		wheels[0].set_meta("flat", true)
		wheels[0].scale.y = 0.5
		print("Колесо спущено!")

func shoot_window():
	if windows.size() > 0:
		windows[0].visible = false
		var particles = GPUParticles3D.new()
		particles.amount = 30
		particles.lifetime = 1.0
		particles.one_shot = true
		particles.explosiveness = 1.0
		
		var mat = StandardMaterial3D.new()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(0.8, 0.9, 1.0, 0.5)
		
		var mesh = BoxMesh.new()
		mesh.material = mat
		mesh.size = Vector3(0.05, 0.05, 0.05)
		
		particles.draw_pass_1 = mesh
		add_child(particles)
		particles.global_position = windows[0].global_position
		print("Стекло разбито!")

func add_dent(pos):
	var dent = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(0.2, 0.2, 0.2)
	dent.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.1, 0.1, 0.1)
	dent.material_override = mat
	add_child(dent)
	dent.global_position = pos
