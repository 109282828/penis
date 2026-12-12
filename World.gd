extends Node3D

var ui_label_money: Label
var ui_label_health: Label
var ui_label_hunger: Label
var ui_label_food: Label
var ui_label_grade: Label
var ui_label_wanted: Label
var ui_label_rep: Label
var ui_label_apt: Label
var ui_label_weapon: Label

var police_spawned = false
var police_instance = null
var helicopter_spawned = false
var helicopter_instance = null
var peer = ENetMultiplayerPeer.new()

# Камера для меню
var menu_camera: Camera3D

func _ready():
	ui_label_money = $UI/MoneyLabel
	ui_label_health = $UI/HealthLabel
	ui_label_hunger = $UI/HungerLabel
	ui_label_food = $UI/FoodLabel
	ui_label_grade = $UI/GradeLabel
	ui_label_wanted = $UI/WantedLabel
	ui_label_rep = $UI/RepLabel
	ui_label_apt = $UI/AptLabel
	ui_label_weapon = $UI/WeaponLabel
	
	# СКРЫВАЕМ ИНТЕРФЕЙС И ИГРОКА ДО НАЧАЛА ИГРЫ
	$UI.hide()
	$Player.hide()
	$Player.set_physics_process(false)
	
	# Создаем камеру для красивого фона
	menu_camera = Camera3D.new()
	menu_camera.position = Vector3(0, 20, 30)
	add_child(menu_camera)
	menu_camera.current = true
	
	show_main_menu()

func _process(delta):
	# Вращаем камеру в меню
	if $MainMenu:
		menu_camera.look_at(Vector3(0, 0, 0))
		menu_camera.rotate_y(delta * 0.2)
	
	# Обновляем UI только если игра запущена
	var player = $Player
	if player and not $MainMenu:
		ui_label_money.text = "Деньги: " + str(player.money) + " Р"
		ui_label_health.text = "Здоровье: " + str(int(player.health))
		ui_label_hunger.text = "Голод: " + str(int(player.hunger))
		ui_label_food.text = "Еда: " + str(player.food) + " (F - съесть)"
		ui_label_grade.text = "Оценка: " + str(player.grade)
		ui_label_rep.text = "Репутация: " + str(player.reputation)
		
		ui_label_apt.text = "Квартира: " + ("Есть" if player.has_apartment else "Нет")
		ui_label_weapon.text = "Оружие: " + ("Пистолет" if player.has_gun else ("Бита" if player.has_weapon else "Нет"))
		
		if player.wanted > 0:
			ui_label_wanted.text = "РОЗЫСК: " + str(player.wanted)
			if not police_spawned: spawn_police()
			if player.wanted >= 5 and not helicopter_spawned: spawn_helicopter()
		else:
			ui_label_wanted.text = "Розыск: нет"
			if police_spawned: despawn_police()
			if helicopter_spawned: despawn_helicopter()

func show_main_menu():
	var menu = CanvasLayer.new()
	menu.name = "MainMenu"
	add_child(menu)
	
	# Делаем меню красивее (полупрозрачный фон)
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.6)
	bg.size = get_viewport().size
	menu.add_child(bg)
	
	var panel = VBoxContainer.new()
	panel.position = Vector2(get_viewport().size.x / 2 - 150, get_viewport().size.y / 2 - 100)
	panel.size = Vector2(300, 200)
	menu.add_child(panel)
	
	var title = Label.new()
	title.text = "NEROX LIFE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(0.6, 0.3, 0.9))
	panel.add_child(title)
	
	var btn_single = Button.new()
	btn_single.text = "ОДИНОЧНАЯ ИГРА"
	btn_single.custom_minimum_size = Vector2(300, 50)
	btn_single.pressed.connect(_on_single_player)
	panel.add_child(btn_single)
	
	var btn_host = Button.new()
	btn_host.text = "СОЗДАТЬ КОМНАТУ"
	btn_host.custom_minimum_size = Vector2(300, 50)
	btn_host.pressed.connect(_on_host_game)
	panel.add_child(btn_host)
	
	var btn_join = Button.new()
	btn_join.text = "ПОДКЛЮЧИТЬСЯ"
	btn_join.custom_minimum_size = Vector2(300, 50)
	btn_join.pressed.connect(_on_join_game)
	panel.add_child(btn_join)

func _on_single_player():
	$MainMenu.queue_free()
	$Player.show()
	$Player.set_physics_process(true)
	$UI.show()
	# Возвращаем камеру игроку
	$Player.get_node("Camera3D").current = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _on_host_game():
	$MainMenu.queue_free()
	$Player.show()
	$Player.set_physics_process(true)
	$UI.show()
	$Player.get_node("Camera3D").current = true
	var room_code = str(randi_range(7000, 9000))
	print("Код комнаты: ", room_code)

func _on_join_game():
	print("Ввод кода (в разработке)")

func spawn_police():
	if ResourceLoader.exists("res://Police.tscn"):
		var police_scene = load("res://Police.tscn")
		police_instance = police_scene.instantiate()
		police_instance.target = $Player
		police_instance.is_chasing = true
		police_instance.global_position = $Player.global_position + Vector3(15, 0, 15)
		add_child(police_instance)
		police_spawned = true

func despawn_police():
	if police_instance:
		police_instance.queue_free()
		police_instance = null
		police_spawned = false

func spawn_helicopter():
	var heli = Node3D.new()
	var mesh = MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	heli.add_child(mesh)
	heli.global_position = $Player.global_position + Vector3(0, 20, 0)
	heli.set_script(load("res://Helicopter.gd"))
	heli.target = $Player
	add_child(heli)
	helicopter_instance = heli
	helicopter_spawned = true

func despawn_helicopter():
	if helicopter_instance:
		helicopter_instance.queue_free()
		helicopter_instance = null
		helicopter_spawned = false
