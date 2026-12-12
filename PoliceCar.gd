extends CharacterBody3D

var target: Node3D
var speed = 20.0
var is_chasing = false

func _ready():
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(2, 1.5, 4)
	mesh.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0, 0, 1) # Синяя
	mesh.material_override = mat
	add_child(mesh)
	
	var light = OmniLight3D.new()
	light.light_color = Color(1, 0, 0) # Красная мигалка
	light.light_energy = 3.0
	light.position = Vector3(0, 1, 0)
	add_child(light)

func _physics_process(delta):
	if is_chasing and target:
		var direction = (target.global_position - global_position).normalized()
		velocity = direction * speed
		move_and_slide()
		look_at(target.global_position, Vector3.UP)
		rotate_y(PI)
		
		# Если догнали (ближе 3 метров)
		if global_position.distance_to(target.global_position) < 3.0:
			if target.has_method("go_to_jail"):
				target.go_to_jail()
				is_chasing = false
				queue_free() # Полиция уезжает после ареста
