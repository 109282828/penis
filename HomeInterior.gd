extends Node3D

var player_ref = null

func _ready():
	player_ref = get_parent().get_node("Player")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		# Проверяем, не смотрим ли мы на кровать
		var space_state = get_world_3d().direct_space_state
		var query = PhysicsRayQueryParameters3D.create(player_ref.global_position, player_ref.global_position - player_ref.global_transform.basis.z * 3.0)
		var result = space_state.intersect_ray(query)
		if result and result.collider.name == "Bed":
			sleep()

func sleep():
	print("Ты поспал. Здоровье восстановлено.")
	# Восстанавливаем здоровье и голод игрока
	player_ref.health = 100.0
	player_ref.hunger = 100.0
	# Возвращаемся в город
	get_tree().change_scene_to_file("res://Main.tscn")
