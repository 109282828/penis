extends CharacterBody3D

var target: Node3D
var speed = 15.0
var is_chasing = false
var is_patrol = false
var patrol_dir = Vector3.ZERO
var patrol_timer = 0.0

func _ready():
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(2, 1.5, 4)
	mesh.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0, 0, 1) # Синий
	mesh.material_override = mat
	add_child(mesh)
	
	var light = OmniLight3D.new()
	light.light_color = Color(1, 0, 0) # Красная мигалка
	light.light_energy = 3.0
	light.position = Vector3(0, 1, 0)
	add_child(light)

func _physics_process(delta):
	# ПАТРУЛЬ (ездит туда-сюда)
	if is_patrol and not is_chasing:
		patrol_timer -= delta
		if patrol_timer <= 0:
			patrol_dir = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
			patrol_timer = randf_range(2.0, 5.0)
		velocity = patrol_dir * speed * 0.5
		move_and_slide()
		look_at(global_position + patrol_dir, Vector3.UP)
		rotate_y(PI)
		
		# Если игрок близко ночью — начинаем погоню
		if target and target.in_house == false and get_parent().is_night:
			if global_position.distance_to(target.global_position) < 20.0:
				is_chasing = true
				print("Полиция заметила тебя ночью!")

	# ПОГОНЯ ЗА ИГРОКОМ
	elif is_chasing and target:
		var direction = (target.global_position - global_position).normalized()
		velocity = direction * speed
		move_and_slide()
		look_at(target.global_position, Vector3.UP)
		rotate_y(PI)
		
		if global_position.distance_to(target.global_position) < 3.0:
			if target.has_method("go_to_jail"):
				target.go_to_jail()
				is_chasing = false
