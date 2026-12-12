extends Node3D

var car_models = []
var car_names = ["car1", "car2", "car3", "car4"]
var mall_model = null
var carshop_model = null

func _ready():
	for name in car_names:
		if ResourceLoader.exists("res://models/" + name + ".glb"):
			car_models.append(load("res://models/" + name + ".glb"))
	
	if car_models.is_empty() and ResourceLoader.exists("res://models/car.glb"):
		car_models.append(load("res://models/car.glb"))
		
	if ResourceLoader.exists("res://models/mall.glb"):
		mall_model = load("res://models/mall.glb")
		
	if ResourceLoader.exists("res://models/carshop.glb"):
		carshop_model = load("res://models/carshop.glb")

func spawn_random_car(pos: Vector3):
	if car_models.is_empty(): return
	var car_scene = car_models.pick_random().instantiate()
	car_scene.position = pos
	car_scene.rotation.y = randf_range(0, PI * 2)
	car_scene.set_script(load("res://CarSystem.gd"))
	
	if not car_scene.get_node_or_null("CollisionShape3D"):
		var col = CollisionShape3D.new()
		var shape = BoxShape3D.new()
		shape.size = Vector3(2, 1.5, 4)
		col.shape = shape
		col.name = "CollisionShape3D"
		car_scene.add_child(col)
		
	add_child(car_scene)

func spawn_mall(pos: Vector3):
	var body = StaticBody3D.new()
	body.name = "Mall"
	body.position = pos
	body.set_script(load("res://MallSystem.gd"))
	
	if mall_model:
		var mall_scene = mall_model.instantiate()
		body.add_child(mall_scene)
	else:
		var mall = MeshInstance3D.new()
		var box = BoxMesh.new()
		box.size = Vector3(60, 30, 60)
		mall.mesh = box
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.6, 0.6, 0.7)
		mall.material_override = mat
		mall.position = Vector3(0, 15, 0)
		body.add_child(mall)
		
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(60, 30, 60)
	col.shape = shape
	col.position = Vector3(0, 15, 0)
	body.add_child(col)
	add_child(body)

func spawn_car_shop(pos: Vector3):
	var body = StaticBody3D.new()
	body.name = "CarShop"
	body.position = pos
	
	if carshop_model:
		var shop_mesh = carshop_model.instantiate()
		body.add_child(shop_mesh)
	else:
		var shop_mesh = MeshInstance3D.new()
		var box = BoxMesh.new()
		box.size = Vector3(20, 10, 20)
		shop_mesh.mesh = box
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.1, 0.3, 0.8)
		shop_mesh.material_override = mat
		shop_mesh.position = Vector3(0, 5, 0)
		body.add_child(shop_mesh)
	
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(20, 10, 20)
	col.shape = shape
	col.position = Vector3(0, 5, 0)
	body.add_child(col)
	add_child(body)
	
	for i in range(3):
		spawn_random_car(pos + Vector3(-6 + (i * 6), 0, -12))

func spawn_police(player: Node3D):
	var police = CharacterBody3D.new()
	police.name = "PoliceCar"
	police.set_script(load("res://PoliceCar.gd"))
	police.target = player
	police.is_chasing = true
	police.position = player.global_position + Vector3(20, 0, 20)
	add_child(police)

func spawn_bar(pos: Vector3):
	var body = StaticBody3D.new()
	body.name = "Bar"
	body.position = pos
	body.set_script(load("res://BarSystem.gd"))
	
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(15, 10, 15)
	mesh.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.5, 0.1, 0.5) # Фиолетовый бар
	mesh.material_override = mat
	mesh.position = Vector3(0, 5, 0)
	body.add_child(mesh)
	
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(15, 10, 15)
	col.shape = shape
	col.position = Vector3(0, 5, 0)
	body.add_child(col)
	add_child(body)

func spawn_gym(pos: Vector3):
	var body = StaticBody3D.new()
	body.name = "Gym"
	body.position = pos
	
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(15, 8, 15)
	mesh.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.8, 0.2) # Зеленая качалка
	mesh.material_override = mat
	mesh.position = Vector3(0, 4, 0)
	body.add_child(mesh)
	
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(15, 8, 15)
	col.shape = shape
	col.position = Vector3(0, 4, 0)
	body.add_child(col)
	add_child(body)
