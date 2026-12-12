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
	
	# НАСТРОЙКА ТУМАНА (чтобы не лагало на огромной карте)
	var env = Environment.new()
	env.fog_enabled = true
	env.fog_light_color = Color(0.4, 0.4, 0.4)
	env.fog_density = 0.005
	var world_env = WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	
	# ГЕНЕРАЦИЯ ГОРОДА (раскидываем 500 зданий по карте)
	generate_city()
	
	# СКРЫВАЕМ ИНТЕРФЕЙС
	$UI.hide()
	$Player.hide()
	$Player.set_physics_process(false)
	
	# КАМЕРА ДЛЯ МЕНЮ
	menu_camera = Camera3D.new()
	menu_camera.position = Vector3(100, 200, 300)
	add_child(menu_camera)
	menu_camera.current = true
	
	show_main_menu()

func generate_city():
	# Создаем 500 зданий (кубов) в случайных местах
	var building_mesh = BoxMesh.new()
	var building_mat = StandardMaterial3D.new()
	building_mat.albedo_color = Color(0.2, 0.2, 0.25) # Темно-серый цвет
	
	for i in range(500):
		var b = MeshInstance3D.new()
		b.mesh = building_mesh
		b.material_override = building_mat
		# Разбрасываем по карте от -2000 до 2000
		var x = randf_range(-2000, 2000)
		var z = randf_range(-2000, 2000)
		var height = randf_range(10, 50) # Высота здания
		b.scale = Vector3(randf_range(5, 15), height, randf_range(5, 15))
		b.position = Vector3(x, height / 2, z)
		add_child(b)

func _process(delta):
	if $MainMenu:
		menu_camera.look_at(Vector3(0, 0, 0))
		menu_camera.rotate_y(delta * 0.1)
	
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

func _on_single_player():
	$MainMenu.queue_free()
	$Player.show()
	$Player.set_physics_process(true)
	$UI.show()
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
