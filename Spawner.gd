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
		
	# Загружаем модель автосалона
	if ResourceLoader.exists("res://models/carshop.glb"):
		carshop_model = load("res://models/carshop.glb")

func spawn_parking_lot(center_pos: Vector3):
	for i in range(5):
		for j in range(2):
			var spot = MeshInstance3D.new()
			var box = BoxMesh.new()
			box.size = Vector3(3, 0.1, 6)
			spot.mesh = box
			var mat = StandardMaterial3D.new()
			mat.albedo_color = Color(0.3, 0.3, 0.3)
			spot.material_override = mat
			spot.position = center_pos + Vector3(i * 4, 0.05, j * 7)
			add_child(spot)
			
			if randf() < 0.7 and not car_models.is_empty():
				spawn_random_car(spot.position + Vector3(0, 0, 3))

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
	if mall_model:
		var mall_scene = mall_model.instantiate()
		mall_scene.position = pos
		var body = StaticBody3D.new()
		var col = CollisionShape3D.new()
		var shape = BoxShape3D.new()
		shape.size = Vector3(60, 30, 60)
		col.shape = shape
		body.add_child(col)
		body.position = pos + Vector3(0, 15, 0)
		add_child(body)
		add_child(mall_scene)
	else:
		var mall = MeshInstance3D.new()
		var box = BoxMesh.new()
		box.size = Vector3(60, 30, 60)
		mall.mesh = box
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.6, 0.6, 0.7)
		mall.material_override = mat
		mall.position = pos + Vector3(0, 15, 0)
		add_child(mall)

func spawn_car_shop(pos: Vector3):
	var body = StaticBody3D.new()
	body.name = "CarShop"
	body.position = pos
	
	if carshop_model:
		# Если скачал модель - ставим её
		var shop_mesh = carshop_model.instantiate()
		body.add_child(shop_mesh)
	else:
		# Если не скачал - ставим синий куб
		var shop_mesh = MeshInstance3D.new()
		var box = BoxMesh.new()
		box.size = Vector3(15, 8, 15)
		shop_mesh.mesh = box
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.1, 0.3, 0.8)
		shop_mesh.material_override = mat
		body.add_child(shop_mesh)
	
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(15, 8, 15)
	col.shape = shape
	col.position = Vector3(0, 4, 0)
	body.add_child(col)
	
	add_child(body)
	print("Автосалон построен!")
