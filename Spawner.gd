extends Node3D

var car_models = []
var car_names = ["car1", "car2", "car3", "car4"]

func _ready():
	# Загружаем модели машин
	for name in car_names:
		if ResourceLoader.exists("res://models/" + name + ".glb"):
			car_models.append(load("res://models/" + name + ".glb"))
	
	if car_models.is_empty():
		print("ВНИМАНИЕ: Модели машин не найдены! Использую car.glb")
		if ResourceLoader.exists("res://models/car.glb"):
			car_models.append(load("res://models/car.glb"))

func spawn_parking_lot(center_pos: Vector3):
	# Создаем разметку парковки (просто серые кубы)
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
			
			# Спавним машину с шансом 70%
			if randf() < 0.7 and not car_models.is_empty():
				spawn_random_car(spot.position + Vector3(0, 0, 3))

func spawn_random_car(pos: Vector3):
	if car_models.is_empty(): return
	
	var car_scene = car_models.pick_random().instantiate()
	car_scene.position = pos
	car_scene.rotation.y = randf_range(0, PI * 2)
	
	# ВАЖНО: Привязываем скрипт машины, чтобы можно было угнать
	car_scene.set_script(load("res://CarSystem.gd"))
	
	# Добавляем коллизию, если её нет (для простоты)
	if not car_scene.get_node_or_null("CollisionShape3D"):
		var col = CollisionShape3D.new()
		var shape = BoxShape3D.new()
		shape.size = Vector3(2, 1.5, 4)
		col.shape = shape
		col.name = "CollisionShape3D"
		car_scene.add_child(col)
		
	add_child(car_scene)

func spawn_mall(pos: Vector3):
	# Создаем большое здание ТЦ (просто куб с текстурой)
	var mall = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(60, 30, 60)
	mall.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.6, 0.6, 0.7) # Светло-серый
	mall.material_override = mat
	mall.position = pos + Vector3(0, 15, 0)
	add_child(mall)
	
	# Добавляем коллизию для ТЦ
	var body = StaticBody3D.new()
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = box.size
	col.shape = shape
	body.add_child(col)
	body.position = pos + Vector3(0, 15, 0)
	add_child(body)
	
	print("ТЦ построен!")
