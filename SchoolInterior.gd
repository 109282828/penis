extends Node3D

var player_ref = null
var test_active = false

func _ready():
	player_ref = get_parent().get_node("Player")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	print("=== ТЫ В ШКОЛЕ ===")
	print("Звенит звонок. Найди свой класс и сядь за парту.")

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		var space_state = get_world_3d().direct_space_state
		var query = PhysicsRayQueryParameters3D.create(player_ref.global_position, player_ref.global_position - player_ref.global_transform.basis.z * 3.0)
		var result = space_state.intersect_ray(query)
		
		if result:
			var target = result.collider
			if target.name == "Desk" and not test_active:
				start_test()
			elif target.name == "ClassDoor":
				exit_school()

func start_test():
	test_active = true
	print("=== КОНТРОЛЬНАЯ РАБОТА ===")
	print("Вопрос: 2 + 2 * 2 = ?")
	print("1) 6")
	print("2) 8")
	print("3) 4")
	# В реальности тут нужно сделать UI с кнопками, 
	# но пока мы просто ждем ввода в консоли для теста
	# Игрок должен ввести правильный ответ в консоль (пока так)

func check_answer(answer):
	if answer == "1" or answer == "6": # Правильный ответ 6
		print("Правильно! Оценка 5.")
		player_ref.grade = 5
	else:
		print("Неправильно! Оценка 2. Мама будет ругаться.")
		player_ref.grade = 2
	test_active = false

func exit_school():
	print("Ты вышел из школы.")
	get_tree().change_scene_to_file("res://Main.tscn")
