extends Node3D

var player_ref = null
var lesson_active = false
var lesson_timer = 600.0 # 10 минут (600 секунд)
var bell_rung = false
var test_active = false

func _ready():
	player_ref = get_parent().get_node("Player")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	print("=== ТЫ В ШКОЛЕ ===")
	ring_bell()

func ring_bell():
	bell_rung = true
	print("=== ЗВОНОК! Урок начался. Сядь за парту! ===")
	
	# Таймер на 20 секунд, чтобы сесть
	await get_tree().create_timer(20.0).timeout
	if not player_ref.is_seated:
		print("Ты не успел сесть! Учитель злится. Розыск +1.")
		player_ref.wanted += 1
	
	# Запускаем урок
	lesson_active = true
	print("Урок начался (длится 10 минут).")
	
	# Ждем конец урока
	await get_tree().create_timer(lesson_timer).timeout
	lesson_active = false
	print("=== УРОК ЗАКОНЧИЛСЯ. ПЕРЕМЕНА! ===")

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		var space_state = get_world_3d().direct_space_state
		var query = PhysicsRayQueryParameters3D.create(player_ref.global_position, player_ref.global_position - player_ref.global_transform.basis.z * 3.0)
		var result = space_state.intersect_ray(query)
		
		if result:
			var target = result.collider
			if target.name == "Desk" and not player_ref.is_seated:
				player_ref.is_seated = true
				print("Ты сел за парту.")
				if lesson_active and not test_active:
					start_test() # Начинаем контрольную во время урока
			elif target.name == "ClassDoor":
				get_tree().change_scene_to_file("res://Main.tscn")
	
	# Пускаем самолетик на кнопку E
	if event is InputEventKey and event.pressed and event.keycode == KEY_E and player_ref.is_seated:
		make_paper_plane()

func start_test():
	test_active = true
	print("=== КОНТРОЛЬНАЯ! ===")
	
	# Создаем UI с вопросами
	var test_ui = CanvasLayer.new()
	test_ui.name = "TestUI"
	add_child(test_ui)
	
	var panel = Panel.new()
	panel.size = Vector2(600, 400)
	panel.position = Vector2(get_viewport().size.x / 2 - 300, get_viewport().size.y / 2 - 200)
	test_ui.add_child(panel)
	
	var label = Label.new()
	label.text = "Вопрос: Сколько будет 5 * 5?"
	label.position = Vector2(50, 50)
	label.add_theme_font_size_override("font_size", 32)
	panel.add_child(label)
	
	var btn1 = Button.new()
	btn1.text = "20"
	btn1.position = Vector2(50, 150)
	btn1.size = Vector2(500, 50)
	btn1.pressed.connect(func(): check_answer(20))
	panel.add_child(btn1)
	
	var btn2 = Button.new()
	btn2.text = "25"
	btn2.position = Vector2(50, 210)
	btn2.size = Vector2(500, 50)
	btn2.pressed.connect(func(): check_answer(25))
	panel.add_child(btn2)
	
	var btn3 = Button.new()
	btn3.text = "30"
	btn3.position = Vector2(50, 270)
	btn3.size = Vector2(500, 50)
	btn3.pressed.connect(func(): check_answer(30))
	panel.add_child(btn3)

func check_answer(answer):
	if answer == 25:
		print("Правильно! Оценка 5.")
		player_ref.grade = 5
	else:
		print("Неправильно! Оценка 2.")
		player_ref.grade = 2
	
	# Закрываем UI
	if has_node("TestUI"):
		get_node("TestUI").queue_free()
	test_active = false

func make_paper_plane():
	print("Ты пустил бумажный самолетик!")
	# Тут логика полета (можно заспавнить 3D-объект и толкнуть его)
	player_ref.wanted += 1
	if player_ref.wanted > 0:
		print("Учитель заметил! Розыск +1.")
