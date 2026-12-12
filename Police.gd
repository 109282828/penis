extends CharacterBody3D

var target: Node3D
var speed = 15.0
var is_chasing = false

func _ready():
	# Создаем визуал полицейской машины (синий куб)
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(2, 1.5, 4)
	mesh.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0, 0, 1) # Синий
	mesh.material_override = mat
	add_child(mesh)
	
	# Добавляем мигалку (красный шар сверху)
	var light = OmniLight3D.new()
	light.light_color = Color(1, 0, 0) # Красный
	light.light_energy = 3.0
	light.position = Vector3(0, 1, 0)
	add_child(light)

func _physics_process(delta):
	if is_chasing and target:
		# Едем к игроку
		var direction = (target.global_position - global_position).normalized()
		velocity = direction * speed
		move_and_slide()
		look_at(target.global_position, Vector3.UP)
		rotate_y(PI) # Разворачиваем модель вперед
		
		# Если догнали (ближе 3 метров)
		if global_position.distance_to(target.global_position) < 3.0:
			if target.has_method("go_to_jail"):
				target.go_to_jail()
				is_chasing = false
				queue_free() # Полиция уезжает после ареста
