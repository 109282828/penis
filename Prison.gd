extends Node3D

var player_ref = null
var zeks = []
var player_in_cell = false

func _ready():
	player_ref = get_node("/root/Main/Player") # Ссылка на игрока
	spawn_zeks()

func spawn_zeks():
	# Спавним 3 зеков в камере
	for i in range(3):
		var zek = CharacterBody3D.new()
		
		# Тело зека (серый куб)
		var mesh = MeshInstance3D.new()
		var box = BoxMesh.new()
		box.size = Vector3(0.5, 1.8, 0.5)
		mesh.mesh = box
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.5, 0.5, 0.5) # Серый (роба)
		mesh.material_override = mat
		zek.add_child(mesh)
		
		# Коллизия
		var col = CollisionShape3D.new()
		var shape = BoxShape3D.new()
		shape.size = Vector3(0.5, 1.8, 0.5)
		col.shape = shape
		zek.add_child(col)
		
		# Скрипт зека
		zek.set_script(load("res://Zek.gd"))
		zek.player_ref = player_ref
		
		# Расставляем по камере
		zek.position = Vector3(randf_range(-3, 3), 1, randf_range(-3, 3))
		add_child(zek)
		zeks.append(zek)

func _process(delta):
	# Проверка, не начал ли зек драку
	for zek in zeks:
		if zek.is_fighting and player_ref:
			# Если игрок близко, зек бьет
			if zek.global_position.distance_to(player_ref.global_position) < 2.0:
				zek.attack_player()
