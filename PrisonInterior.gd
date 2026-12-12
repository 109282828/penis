extends Node3D

var player_ref = null
var zeks = []

func _ready():
	player_ref = get_parent().get_node("Player")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	print("=== ТЫ В ПОЛИЦЕЙСКОМ УЧАСТКЕ ===")
	
	generate_prison()
	spawn_zeks()
	
	# Через 30 секунд мама забирает тебя
	await get_tree().create_timer(30.0).timeout
	mom_takes_you_home()

func generate_prison():
	# Пол
	var floor_mesh = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(20, 20)
	floor_mesh.mesh = plane
	var mat_floor = StandardMaterial3D.new()
	mat_floor.albedo_color = Color(0.2, 0.2, 0.2)
	floor_mesh.material_override = mat_floor
	add_child(floor_mesh)
	
	# Стены (коробка)
	var wall_mat = StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.4, 0.4, 0.4)
	
	var wall1 = MeshInstance3D.new()
	var box1 = BoxMesh.new()
	box1.size = Vector3(20, 5, 1)
	wall1.mesh = box1
	wall1.material_override = wall_mat
	wall1.position = Vector3(0, 2.5, -10)
	add_child(wall1)
	
	var wall2 = MeshInstance3D.new()
	wall2.mesh = box1
	wall2.material_override = wall_mat
	wall2.position = Vector3(0, 2.5, 10)
	add_child(wall2)
	
	var wall3 = MeshInstance3D.new()
	var box3 = BoxMesh.new()
	box3.size = Vector3(1, 5, 20)
	wall3.mesh = box3
	wall3.material_override = wall_mat
	wall3.position = Vector3(-10, 2.5, 0)
	add_child(wall3)
	
	var wall4 = MeshInstance3D.new()
	wall4.mesh = box3
	wall4.material_override = wall_mat
	wall4.position = Vector3(10, 2.5, 0)
	add_child(wall4)
	
	# Решетка (посередине камеры)
	var bars = MeshInstance3D.new()
	var box_bars = BoxMesh.new()
	box_bars.size = Vector3(20, 5, 0.2)
	bars.mesh = box_bars
	var mat_bars = StandardMaterial3D.new()
	mat_bars.albedo_color = Color(0.6, 0.6, 0.6)
	mat_bars.metallic = 1.0
	bars.material_override = mat_bars
	bars.position = Vector3(0, 2.5, 0)
	add_child(bars)

func spawn_zeks():
	for i in range(3):
		var zek = CharacterBody3D.new()
		zek.name = "Zek"
		zek.set_script(load("res://Zek.gd"))
		zek.position = Vector3(randf_range(-5, 5), 1, randf_range(2, 8)) # Спавн за решеткой
		
		# Простая модель зека (серый куб)
		var mesh = MeshInstance3D.new()
		var box = BoxMesh.new()
		box.size = Vector3(0.8, 1.8, 0.8)
		mesh.mesh = box
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.5, 0.5, 0.5)
		mesh.material_override = mat
		zek.add_child(mesh)
		
		var col = CollisionShape3D.new()
		var shape = CapsuleShape3D.new()
		col.shape = shape
		zek.add_child(col)
		
		add_child(zek)
		zeks.append(zek)

func mom_takes_you_home():
	print("Мама приехала и забрала тебя из участка.")
	print("Дома она отпиздила тебя ремнем!")
	player_ref.health -= 20
	# Возвращаем игрока в город
	get_tree().change_scene_to_file("res://Main.tscn")
