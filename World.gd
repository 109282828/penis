extends Node3D

var ui_label_money: Label
var ui_label_wanted: Label
var menu_camera: Camera3D
var main_menu: CanvasLayer
var loading_screen: CanvasLayer

var models = {}
var city_generated = false
var is_loading = false

func _ready():
	ui_label_money = $UI/Panel/MoneyLabel
	ui_label_wanted = $UI/Panel/WantedLabel
	
	$UI.hide()
	$Player.hide()
	$Player.set_physics_process(false)
	
	# Красивое окружение (свет, небо, цвета)
	setup_environment()
	
	# Камера для меню
	menu_camera = Camera3D.new()
	menu_camera.position = Vector3(0, 100, 100)
	add_child(menu_camera)
	menu_camera.current = true
	
	show_main_menu()

func setup_environment():
	var env = Environment.new()
	
	# НЕБО
	env.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.2, 0.4, 0.8) # Голубое небо
	sky_mat.sky_horizon_color = Color(0.7, 0.6, 0.5) # Закат у горизонта
	sky.sky_material = sky_mat
	env.sky = sky
	
	# ТУМАН
	env.fog_enabled = true
	env.fog_light_color = Color(0.7, 0.7, 0.8)
	env.fog_density = 0.002
	
	# СВЕЧЕНИЕ (Glow)
	env.glow_enabled = true
	env.glow_intensity = 0.5
	
	var world_env = WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

func start_game(is_multiplayer: bool = false):
	if is_loading: return
	is_loading = true
	
	if main_menu:
		main_menu.queue_free()
		
	loading_screen = CanvasLayer.new()
	loading_screen.set_script(load("res://LoadingScreen.gd"))
	add_child(loading_screen)
	
	await get_tree().process_frame
	load_models()
	await generate_city_optimized()
	
	loading_screen.queue_free()
	$Player.show()
	$Player.set_physics_process(true)
	$UI.show()
	$Player.get_node("Camera3D").current = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	# Спавн в квартире (рядом с домом)
	$Player.global_position = Vector3(0, 2, 45)
	
	if is_multiplayer:
		var mm = Node.new()
		mm.set_script(load("res://MultiplayerManager.gd"))
		mm.name = "MultiplayerManager"
		add_child(mm)
		mm.host_game()
	
	print("Игра началась!")

func load_models():
	var model_names = [
		"house", "school", "shop", "business", "pawnshop",
		"car", "tree", "lamp", "bench", "trash", "grass"
	]
	for m_name in model_names:
		var path = "res://models/" + m_name + ".glb"
		if ResourceLoader.exists(path):
			models[m_name] = load(path)

func generate_city_optimized():
	if city_generated: return
	city_generated = true
	
	# --- 1. ЗЕМЛЯ (Асфальт) ---
	var floor_mesh = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(2000, 2000)
	floor_mesh.mesh = plane
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.2, 0.22) # Темно-серый асфальт
	floor_mesh.material_override = mat
	add_child(floor_mesh)
	
	await get_tree().process_frame
	
	# --- 2. УНИКАЛЬНЫЕ ЗДАНИЯ ---
	spawn_model("house", Vector3(0, 0, 50), Vector3(2, 2, 2))
	spawn_model("school", Vector3(100, 0, 100), Vector3(2, 2, 2))
	spawn_model("shop", Vector3(-50, 0, 50), Vector3(1.5, 1.5, 1.5))
	spawn_model("business", Vector3(-100, 0, -100), Vector3(2, 3, 2))
	spawn_model("pawnshop", Vector3(-50, 0, -50), Vector3(1.5, 1.5, 1.5))
	
	await get_tree().process_frame
	
	# --- 3. ОБЫЧНЫЕ ДОМА (Разноцветные) ---
	var count = 0
	for x in range(-500, 500, 80):
		for z in range(-500, 500, 80):
			if abs(x) < 150 and abs(z) < 150: continue
			
			# Спавним здание с рандомным цветом, если нет текстуры
			var b = spawn_model("house", Vector3(x, 0, z), Vector3(randf_range(1.0, 2.0), randf_range(1.0, 2.0), randf_range(1.0, 2.0)))
			if b:
				# Красим куб в случайный цвет (кирпич, бетон, стекло)
				var mesh = b.get_child(0)
				if mesh is MeshInstance3D:
					var m = StandardMaterial3D.new()
					m.albedo_color = Color(randf_range(0.2, 0.6), randf_range(0.2, 0.5), randf_range(0.3, 0.7))
					m.emission_enabled = true
					m.emission = Color(randf_range(0.0, 0.3), randf_range(0.0, 0.3), randf_range(0.0, 0.5))
					mesh.material_override = m
					
			count += 1
			if count % 10 == 0:
				await get_tree().process_frame
	
	# --- 4. МЕЛОЧИ (Деревья, фонари, трава) ---
	for i in range(100):
		var rx = randf_range(-500, 500)
		var rz = randf_range(-500, 500)
		var rand_item = ["tree", "lamp", "bench", "trash"].pick_random()
		spawn_model(rand_item, Vector3(rx, 0, rz), Vector3(1, 1, 1))
		if i % 10 == 0:
			await get_tree().process_frame
			
	# ТРАВА
	if models.has("grass"):
		var grass_gen = Node3D.new()
		grass_gen.set_script(load("res://GrassGenerator.gd"))
		add_child(grass_gen)
		grass_gen.generate_grass(models["grass"], 1500, 2000)
		await get_tree().process_frame

	# --- 5. СПЕЦИАЛЬНЫЕ ЗДАНИЯ ---
	var spawner = Node3D.new()
	spawner.set_script(load("res://Spawner.gd"))
	spawner.name = "Spawner"
	add_child(spawner)
	
	spawner.spawn_mall(Vector3(200, 0, -200))
	spawner.spawn_car_shop(Vector3(150, 0, 0))
	spawner.spawn_hospital(Vector3(-200, 0, 200))
	spawner.spawn_police_station(Vector3(200, 0, 200))
	spawner.spawn_gun_shop(Vector3(-150, 0, 0))
	spawner.spawn_bar(Vector3(-250, 0, 0))
	spawner.spawn_gym(Vector3(0, 0, 250))
	
	# --- 6. ПАРКОВКИ ---
	spawner.spawn_parking_lot(Vector3(-250, 0, -200))
	spawner.spawn_parking_lot(Vector3(300, 0, 100))

func spawn_model(model_name: String, pos: Vector3, scale_vec: Vector3):
	if not models.has(model_name): return null
	
	var body = StaticBody3D.new()
	body.position = pos
	body.name = model_name
	
	var mesh_inst = MeshInstance3D.new()
	mesh_inst.mesh = models[model_name].duplicate()
	mesh_inst.scale = scale_vec
	body.add_child(mesh_inst)
	
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(10 * scale_vec.x, 10 * scale_vec.y, 10 * scale_vec.z)
	col.shape = shape
	col.position = Vector3(0, 5 * scale_vec.y, 0)
	body.add_child(col)
	add_child(body)
	return body

func show_main_menu():
	main_menu = CanvasLayer.new()
	main_menu.name = "MainMenu"
	add_child(main_menu)
	
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.6)
	bg.size = get_viewport().size
	main_menu.add_child(bg)
	
	var panel = Panel.new()
	panel.size = Vector2(600, 500)
	panel.position = Vector2(get_viewport().size.x / 2 - 300, get_viewport().size.y / 2 - 250)
	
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
	title.position = Vector2(0, 30)
	title.size = Vector2(600, 80)
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(0.8, 0.3, 1.0))
	panel.add_child(title)
	
	var btn_play = Button.new()
	btn_play.text = "ОДИНОЧНАЯ ИГРА"
	btn_play.position = Vector2(150, 150)
	btn_play.size = Vector2(300, 50)
	btn_play.add_theme_font_size_override("font_size", 20)
	btn_play.pressed.connect(func(): start_game(false))
	panel.add_child(btn_play)
	
	var btn_host = Button.new()
	btn_host.text = "СОЗДАТЬ КОМНАТУ"
	btn_host.position = Vector2(150, 220)
	btn_host.size = Vector2(300, 50)
	btn_host.add_theme_font_size_override("font_size", 20)
	btn_host.pressed.connect(func(): start_game(true))
	panel.add_child(btn_host)
	
	var btn_join = Button.new()
	btn_join.text = "ПОДКЛЮЧИТЬСЯ"
	btn_join.position = Vector2(150, 290)
	btn_join.size = Vector2(300, 50)
	btn_join.add_theme_font_size_override("font_size", 20)
	btn_join.pressed.connect(func(): start_game(true))
	panel.add_child(btn_join)
	
	var btn_exit = Button.new()
	btn_exit.text = "ВЫХОД"
	btn_exit.position = Vector2(150, 380)
	btn_exit.size = Vector2(300, 50)
	btn_exit.add_theme_font_size_override("font_size", 20)
	btn_exit.pressed.connect(func(): get_tree().quit())
	panel.add_child(btn_exit)

func _process(delta):
	if main_menu:
		var time = Time.get_ticks_msec() / 1000.0
		menu_camera.position = Vector3(sin(time * 0.2) * 300, 150, cos(time * 0.2) * 300)
		menu_camera.look_at(Vector3(0, 0, 0))
	
	var player = get_tree().get_first_node_in_group("Player")
	if player and not main_menu:
		ui_label_money.text = "Деньги: " + str(player.money) + " Р"
		ui_label_wanted.text = "Розыск: " + str(player.wanted)
