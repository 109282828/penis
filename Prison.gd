extends Node3D

var player_ref = null
var mom: CharacterBody3D = null

func _ready():
	player_ref = get_parent().get_node("Player")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	print("=== ТЫ В ПОЛИЦЕЙСКОМ УЧАСТКЕ ===")
	print("Жди, мама приедет за тобой.")
	
	# Создаем маму (зеленый куб) в участке
	mom = CharacterBody3D.new()
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(0.8, 1.8, 0.8)
	mesh.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0, 1, 0) # Зеленая мама
	mesh.material_override = mat
	mom.add_child(mesh)
	
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(0.8, 1.8, 0.8)
	col.shape = shape
	mom.add_child(col)
	
	# Мама появляется в участке
	mom.position = Vector3(0, 1, -5)
	add_child(mom)
	
	# Мама идет к игроку
	await get_tree().create_timer(2.0).timeout
	print("Мама: Я забираю тебя домой, и дома мы поговорим!")
	
	# Телепортируем игрока и маму домой
	player_ref.in_jail = false
	player_ref.global_position = Vector3(0, 2, 5) # Дом
	mom.global_position = Vector3(2, 2, 5) # Рядом с игроком
	
	# Отдаем управление обратно игре
	get_tree().change_scene_to_file("res://Main.tscn")
