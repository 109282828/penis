extends Node3D

var ui_label_money: Label
var ui_label_health: Label
var ui_label_wanted: Label
var menu_camera: Camera3D
var main_menu: CanvasLayer
var loading_screen: CanvasLayer

var models = {}

func _ready():
	ui_label_money = $UI/Panel/MoneyLabel
	ui_label_health = $UI/Panel/HealthLabel
	ui_label_wanted = $UI/Panel/WantedLabel
	
	$UI.hide()
	$Player.hide()
	$Player.set_physics_process(false)
	
	# ВКЛЮЧАЕМ ЗАГРУЗОЧНЫЙ ЭКРАН
	loading_screen = CanvasLayer.new()
	loading_screen.set_script(load("res://LoadingScreen.gd"))
	add_child(loading_screen)
	
	# ЖДЕМ 2 СЕКУНДЫ
	await get_tree().create_timer(2.0).timeout
	
	setup_environment()
	load_models()
	generate_city()
	
	# ГЕНЕРАЦИЯ 3D ТРАВЫ
	if ResourceLoader.exists("res://models/grass.glb"):
		var grass_scene = load("res://models/grass.glb")
		var grass_gen = Node3D.new()
		grass_gen.set_script(load("res://GrassGenerator.gd"))
		add_child(grass_gen)
		grass_gen.generate_grass(grass_scene, 2000, 3000)
		
	# СПАВН ПАРКОВОК И ТЦ
	var spawner = Node3D.new()
	spawner.set_script(load("res://Spawner.gd"))
	add_child(spawner)
	
	# Спавним ТЦ в центре
	spawner.spawn_mall(Vector3(200, 0, -200))
	# Спавним 3 парковки в разных местах
	spawner.spawn_parking_lot(Vector3(-200, 0, 200))
	spawner.spawn_parking_lot(Vector3(300, 0, 100))
	spawner.spawn_parking_lot(Vector3(-300, 0, -100))
	
	# УБИРАЕМ ЗАГРУЗОЧНЫЙ ЭКРАН
	loading_screen.queue_free()
	
	# НАСТРАИВАЕМ КАМЕРУ ДЛЯ МЕНЮ
	menu_camera = Camera3D.new()
	menu_camera.position = Vector3(0, 300, 300)
	add_child(menu_camera)
	menu_camera.current = true
	
	show_main_menu()

func setup_environment():
	var env = Environment.new()
	env.fog_enabled = true
	env.fog_light_color = Color(0.7, 0.7, 0.8)
	env.fog_density = 0.001
	env.glow_enabled = true
	env.glow_intensity = 0.8
	
	var world_env = WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

func load_models():
	var model_names = [
		"house", "school", "shop", "business", "pawnshop", "prison",
		"car", "police_car", "bike",
		"tree", "bush", "lamp", "bench", "trash", "traffic_light", "sign", "bus_stop", "mailbox", "hydrant",
		"desk", "chair", "bed", "sofa", "table", "tv", "toilet", "bars", "loot"
	]
	
	for m_name in model_names:
		var path = "res://models/" + m_name + ".glb"
		if ResourceLoader.exists(path):
			models[m_name] = load(path)
		else:
			print("ВНИМАНИЕ: Файл не найден: ", path)

func generate_city():
	# ПОЛ (АСФАЛЬТ)
	var floor_mesh = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(4000, 4000)
	floor_mesh.mesh = plane
	var floor_mat = StandardMaterial3D.new()
	if ResourceLoader.exists("res://textures/asphalt.jpg"):
		floor_mat.albedo_texture = load("res://textures/asphalt.jpg")
		floor_mat.uv1_scale = Vector3(100, 100, 1)
	else:
		floor_mat.albedo_color = Color(0.15, 0.15, 0.15)
	floor_mesh.material_override = floor_mat
	add_child(floor_mesh)
	
	# УНИКАЛЬНЫЕ ЗДАНИЯ
	spawn_model("house", Vector3(0, 0, 50), Vector3(2, 2, 2))
	spawn_model("school", Vector3(100, 0, 100), Vector3(2, 2, 2))
	spawn_model("shop", Vector3(-50, 0, 50), Vector3(1.5, 1.5, 1.5))
	spawn_model("business", Vector3(-100, 0, -100), Vector3(2, 3, 2))
	spawn_model("pawnshop", Vector3(-50, 0, -50), Vector3(1.5, 1.5, 1.5))
	
	# ГЕНЕРАЦИЯ ОБЫЧНЫХ ДОМОВ
	for x in range(-1000, 1000, 80):
		for z in range(-1000, 1000, 80):
			if abs(x) < 150 and abs(z) < 150: continue
			var random_model = "house"
			spawn_model(random_model, Vector3(x, 0, z), Vector3(randf_range(1.0, 2.0), randf_range(1.0, 2.0), randf_range(1.0, 2.0)))
			
	# РАССТАНОВКА УЛИЧНЫХ МЕЛОЧЕЙ
	for i in range(300):
		var rx = randf_range(-1000, 1000)
		var rz = randf_range(-1000, 1000)
		var rand_item = ["tree", "bush", "lamp", "bench", "trash", "mailbox", "hydrant"].pick_random()
		spawn_model(rand_item, Vector3(rx, 0, rz), Vector3(1, 1, 1))

func spawn_model(model_name: String, pos: Vector3, scale_vec: Vector3):
	if not models.has(model_name):
		var box = MeshInstance3D.new()
		box.mesh = BoxMesh.new()
		box.position = pos + Vector3(0, 2, 0)
		add_child(box)
		return
		
	var body = StaticBody3D.new()
	body.position = pos
	body.name = model_name
	
	var mesh_inst = MeshInstance3D.new()
	mesh_inst.mesh = models[model_name].duplicate()
	mesh_inst.scale = scale_vec
	body.add_child(mesh_inst)
	
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	
	if ["house", "school", "shop", "business", "pawnshop"].has(model_name):
		shape.size = Vector3(10 * scale_vec.x, 10 * scale_vec.y, 10 * scale_vec.z)
		col.position = Vector3(0, 5 * scale_vec.y, 0)
	else:
		shape.size = Vector3(1, 2, 1)
		col.position = Vector3(0, 1, 0)
		
	col.shape = shape
	body.add_child(col)
	add_child(body)

func show_main_menu():
	main_menu = CanvasLayer.new()
	main_menu.name = "MainMenu"
	add_child(main_menu)
	
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.6)
	bg.size = get_viewport().size
	main_menu.add_child(bg)
	
	var panel = Panel.new()
	panel.size = Vector2(600, 400)
	panel.position = Vector2(get_viewport().size.x / 2 - 300, get_viewport().size.y / 2 - 200)
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.02, 0.1, 0.95)
	style.border_width_left = 4
	style.border_width_right = 4
	style.border_width_top = 4
	style.border_width_bottom = 4
	style.border_color = Color(0.8, 0.3, 1.0)
	style.corner_radius_top_left = 20
	style.corner_radius_top_right = 20
	style.corner_radius_bottom_left = 20
	style.corner_radius_bottom_right = 20
	panel.add_theme_stylebox_override("panel", style)
	main_menu.add_child(panel)
	
	var title = Label.new()
	title.text = "YOUNG HUSTLE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 50)
	title.size = Vector2(600, 80)
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(0.8, 0.3, 1.0))
	panel.add_child(title)
	
	var btn_play = Button.new()
	btn_play.text = "НАЧАТЬ ИГРУ"
	btn_play.position = Vector2(150, 200)
	btn_play.size = Vector2(300, 60)
	btn_play.add_theme_font_size_override("font_size", 24)
	btn_play.pressed.connect(func(): start_game())
	panel.add_child(btn_play)
	
	var btn_exit = Button.new()
	btn_exit.text = "ВЫХОД"
	btn_exit.position = Vector2(150, 300)
	btn_exit.size = Vector2(300, 60)
	btn_exit.add_theme_font_size_override("font_size", 24)
	btn_exit.pressed.connect(func(): get_tree().quit())
	panel.add_child(btn_exit)

func start_game():
	if main_menu:
		main_menu.queue_free()
	$Player.show()
	$Player.set_physics_process(true)
	$UI.show()
	$Player.get_node("Camera3D").current = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _process(delta):
	if main_menu:
		var time = Time.get_ticks_msec() / 1000.0
		menu_camera.position = Vector3(sin(time * 0.1) * 300, 200, cos(time * 0.1) * 300)
		menu_camera.look_at(Vector3(0, 0, 0))
	
	var player = get_tree().get_first_node_in_group("Player")
	if player and not main_menu:
		ui_label_money.text = "Деньги: " + str(player.money) + " Р"
		ui_label_health.text = "Здоровье: " + str(int(player.health))
		ui_label_wanted.text = "Розыск: " + str(player.wanted)
