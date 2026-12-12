extends Node3D

var player_ref = null

func _ready():
	player_ref = get_parent().get_node("Player")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	print("=== ТЫ В ПОЛИЦЕЙСКОМ УЧАСТКЕ ===")
	print("Жди 10 секунд, мама приедет за тобой.")
	
	# Ждем 10 секунд (для теста, в реальности 2 минуты)
	await get_tree().create_timer(10.0).timeout
	
	# Мама забирает
	print("Мама приехала и забрала тебя.")
	player_ref.in_jail = false
	# Телепорт домой
	player_ref.global_position = Vector3(0, 2, 5)
	# Мама бьет
	player_ref.health -= 20
	print("Дома мама отпиздила тебя ремнем! Здоровье: ", player_ref.health)
	
	# Возвращаемся на главную сцену (город)
	get_tree().change_scene_to_file("res://Main.tscn")
