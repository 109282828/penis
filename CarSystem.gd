extends CharacterBody3D

var speed = 0.0
var max_speed = 40.0
var acceleration = 20.0
var steering = 2.0
var is_occupied = false
var hit_cooldown = 0.0
var has_loot_in_trunk = false

func _ready():
	auto_detect_parts()

func auto_detect_parts():
	for child in find_children("*", "MeshInstance3D", true, false):
		var name_lower = child.name.to_lower()
		if "wheel" in name_lower or "tire" in name_lower:
			pass
		elif "window" in name_lower or "glass" in name_lower:
			pass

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
		
		for i in get_slide_collision_count():
			var collision = get_slide_collision(i)
			var target = collision.get_collider()
			
			if target and hit_cooldown <= 0:
				if target.has_method("take_damage"):
					target.take_damage(100, -transform.basis.z * 30)
					hit_cooldown = 0.5
					add_dent(collision.get_position())

func interact_trunk(player):
	if has_loot_in_trunk:
		has_loot_in_trunk = false
		player.money += 1000
		print("Ты нашел в багажнике 1000 Р!")
	else:
		print("В багажнике пусто.")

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
