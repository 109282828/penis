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
var school_system: Node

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
	
	# --- НАСТРОЙКА КРАСИВОГО ОКРУЖЕНИЯ (КАК В GTA) ---
	setup_environment()
	
	# Создаем систему школы
	school_system = Node.new()
	school_system.set_script(load("res://SchoolSystem.gd"))
	school_system.name = "SchoolSystem"
	add_child(school_system)
	
	# ГЕНЕРАЦИЯ КРАСИВОГО ГОРОДА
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

func setup_environment():
	var env = Environment.new()
	
	# Небо и солнце
	var sky = Sky.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.2, 0.4, 0.8) # Голубое небо
	sky_mat.sky_horizon_color = Color(0.8, 0.6, 0.4) # Оранжевый закат у горизонта
	sky_mat.sun_angle_max = 30.0
	sky_mat.sun_curve = 0.15
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	
	# Туман (глубина)
	env.fog_enabled = true
	env.fog_light_color = Color(0.7, 0.7, 0.8)
	env.fog_density = 0.002
	
	# Освещение и тени
	env.ssao_enabled = true
	env.ssao_radius = 2.0
	env.ssao_intensity = 2.0
	env.glow_enabled = true
	env.glow_intensity = 0.5
	
	var world_env = WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

func generate_city():
	var building_mesh = BoxMesh.new()
	
	for i in range(200): # 200 зданий (чтобы не лагало)
		var b = MeshInstance3D.new()
		b.mesh = building_mesh
		
		# РАЗНОЦВЕТНЫЕ ЗДАНИЯ (случайный цвет)
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(randf_range(0.2, 0.8), randf_range(0.2, 0.8), randf_range(0.2, 0.8))
		mat.roughness = 0.8 # Матовые стены
		b.material_override = mat
		
		# Разбрасываем по карте
		var x = randf_range(-1000, 1000)
		var z = randf_range(-1000, 1000)
		var height = randf_range(10, 40)
		b.scale = Vector3(randf_range(5, 10), height, randf_range(5, 10))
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
		else:
			ui_label_wanted.text = "Розыск: нет"

func show_main_menu():
	var menu = CanvasLayer.new()
	menu.name = "MainMenu"
	add_child(menu)
	
	# Полупрозрачный фон
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.5)
	bg.size = get_viewport().size
	menu.add_child(bg)
	
	var panel = VBoxContainer.new()
	panel.position = Vector2(get_viewport().size.x / 2 - 150, get_viewport().size.y / 2 - 100)
	panel.size = Vector2(300, 200)
	menu.add_child(panel)
	
	var title = Label.new()
	title.text = "NEROX LIFE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(0.9, 0.3, 0.1)) # Оранжевый текст
	panel.add_child(title)
	
	var btn_single = Button.new()
	btn_single.text = "ОДИНОЧНАЯ ИГРА"
	btn_single.custom_minimum_size = Vector2(300, 50)
	btn_single.add_theme_font_size_override("font_size", 24)
	btn_single.pressed.connect(_on_single_player)
	panel.add_child(btn_single)
	
	var btn_host = Button.new()
	btn_host.text = "СОЗДАТЬ КОМНАТУ"
	btn_host.custom_minimum_size = Vector2(300, 50)
	btn_host.add_theme_font_size_override("font_size", 24)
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
	print("Твоя комната создана! Код для друга: ", room_code)
