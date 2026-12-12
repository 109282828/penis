extends Node3D

var player_ref = null
var models = {}

func _ready():
	player_ref = get_parent().get_node("Player")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	print("=== ТЫ В СВОЕЙ КВАРТИРЕ ===")
	
	load_models()
	generate_room()

func load_models():
	# Загружаем мебель, если она есть в папке models
	var items = ["bed", "sofa", "tv", "table"]
	for item in items:
		if ResourceLoader.exists("res://models/" + item + ".glb"):
			models[item] = load("res://models/" + item + ".glb")

func generate_room():
	# 1. Пол
	var floor_mesh = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(15, 15)
	floor_mesh.mesh = plane
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.5, 0.4, 0.3) # Деревянный пол
	floor_mesh.material_override = mat
	add_child(floor_mesh)
	
	# 2. Стены (коробка)
	var wall_mat = StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.8, 0.8, 0.8)
	
	var wall1 = MeshInstance3D.new()
	var box1 = BoxMesh.new()
	box1.size = Vector3(15, 3, 1)
	wall1.mesh = box1
	wall1.material_override = wall_mat
	wall1.position = Vector3(0, 1.5, -7.5)
	add_child(wall1)
	
	var wall2 = MeshInstance3D.new()
	wall2.mesh = box1
	wall2.material_override = wall_mat
	wall2.position = Vector3(0, 1.5, 7.5)
	add_child(wall2)
	
	var wall3 = MeshInstance3D.new()
	var box3 = BoxMesh.new()
	box3.size = Vector3(1, 3, 15)
	wall3.mesh = box3
	wall3.material_override = wall_mat
	wall3.position = Vector3(-7.5, 1.5, 0)
	add_child(wall3)
	
	var wall4 = MeshInstance3D.new()
	wall4.mesh = box3
	wall4.material_override = wall_mat
	wall4.position = Vector3(7.5, 1.5, 0)
	add_child(wall4)
	
	# 3. Мебель (Кровать, Диван, ТВ)
	spawn_furniture("bed", Vector3(-3, 0, -4), Vector3(2, 2, 2))
	spawn_furniture("sofa", Vector3(3, 0, 0), Vector3(2, 2, 2))
	spawn_furniture("tv", Vector3(3, 1, -7), Vector3(1.5, 1.5, 1.5))
	
	# 4. Дверь выхода
	var door = StaticBody3D.new()
	door.name = "ExitDoor"
	door.position = Vector3(0, 1.5, 7.5)
	
	var door_mesh = MeshInstance3D.new()
	var door_box = BoxMesh.new()
	door_box.size = Vector3(2, 3, 0.2)
	door_mesh.mesh = door_box
	var mat_door = StandardMaterial3D.new()
	mat_door.albedo_color = Color(0.4, 0.2, 0.1)
	door_mesh.material_override = mat_door
	door.add_child(door_mesh)
	
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(2, 3, 0.2)
	col.shape = shape
	door.add_child(col)
	
	add_child(door)

func spawn_furniture(model_name: String, pos: Vector3, scale_vec: Vector3):
	if not models.has(model_name):
		return
	
	var item = models[model_name].instantiate()
	item.position = pos
	item.scale = scale_vec
	
	# Добавляем коллизию для кровати (чтобы можно было на нее нажать)
	if model_name == "bed":
		var body = StaticBody3D.new()
		body.name = "Bed"
		body.position = pos
		var col = CollisionShape3D.new()
		var shape = BoxShape3D.new()
		shape.size = Vector3(2, 1, 3)
		col.shape = shape
		col.position = Vector3(0, 0.5, 0)
		body.add_child(col)
		add_child(body)
		
	add_child(item)

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		var space_state = get_world_3d().direct_space_state
		var query = PhysicsRayQueryParameters3D.create(player_ref.camera.global_position, player_ref.camera.global_position - player_ref.camera.global_transform.basis.z * 3.0)
		var result = space_state.intersect_ray(query)
		
		if result:
			var target = result.collider
			if target.name == "Bed":
				sleep_and_save()
			elif target.name == "ExitDoor":
				get_tree().change_scene_to_file("res://Main.tscn")

func sleep_and_save():
	print("Ты поспал в кровати. Здоровье и голод восстановлены.")
	player_ref.health = 100
	player_ref.hunger = 100
	# Сохраняем игру
	player_ref.save_system.save_game(player_ref)
	print("Прогресс сохранен!")
