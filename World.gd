extends Node3D

var ui_label_money: Label
var ui_label_health: Label
var ui_label_wanted: Label
var menu_camera: Camera3D

func _ready():
	ui_label_money = $UI/MoneyLabel
	ui_label_health = $UI/HealthLabel
	ui_label_wanted = $UI/WantedLabel
	
	# СКРЫВАЕМ ИНТЕРФЕЙС
	$UI.hide()
	$Player.hide()
	$Player.set_physics_process(false)
	
	# ГЕНЕРИРУЕМ ГОРОД
	generate_city()
	
	# КАМЕРА ДЛЯ МЕНЮ (Летает сверху)
	menu_camera = Camera3D.new()
	menu_camera.position = Vector3(0, 80, 80)
	add_child(menu_camera)
	menu_camera.current = true
	
	show_main_menu()

func generate_city():
	# 1. Асфальт (пол)
	var floor_mesh = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(2000, 2000)
	floor_mesh.mesh = plane
	var floor_mat = StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.2, 0.2, 0.2) # Темный асфальт
	floor_mesh.material_override = floor_mat
	add_child(floor_mesh)
	
	# 2. Генерируем дома (кварталы)
	for x in range(-400, 400, 40):
		for z in range(-400, 400, 40):
			# Пропускаем центр (там будет спавн игрока)
			if abs(x) < 40 and abs(z) < 40: continue
			
			var building = MeshInstance3D.new()
			var box = BoxMesh.new()
			var height = randf_range(10, 60) # Разная высота
			box.size = Vector3(randf_range(15, 25), height, randf_range(15, 25))
			building.mesh = box
			
			# Разные цвета зданий
			var mat = StandardMaterial3D.new()
			mat.albedo_color = Color(randf_range(0.3, 0.7), randf_range(0.3, 0.7), randf_range(0.3, 0.7))
			building.material_override = mat
			building.position = Vector3(x, height / 2, z)
			add_child(building)
			
			# Коллизия для дома (чтобы нельзя было пройти сквозь)
			var body = StaticBody3D.new()
			var col = CollisionShape3D.new()
			var shape = BoxShape3D.new()
			shape.size = box.size
			col.shape = shape
			body.add_child(col)
			building.add_child(body)

	# 3. Фонари (свет)
	for i in range(50):
		var light = OmniLight3D.new()
		light.position = Vector3(randf_range(-400, 400), 10, randf_range(-400, 400))
		light.light_color = Color(1, 0.8, 0.6) # Желтоватый свет
		light.light_energy = 5.0
		light.omni_range = 30.0
		add_child(light)

func show_main_menu():
	var menu = CanvasLayer.new()
	menu.name = "MainMenu"
	add_child(menu)
	
	# Меню на четверть экрана (в левом нижнем углу)
	var panel = Panel.new()
	panel.size = Vector2(400, 300)
	panel.position = Vector2(50, get_viewport().size.y - 350)
	# Стилизуем панель (фиолетовая рамка)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.05, 0.15, 0.9)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.8, 0.3, 1.0)
	panel.add_theme_stylebox_override("panel", style)
	menu.add_child(panel)
	
	# Заголовок
	var title = Label.new()
	title.text = "NEROX LIFE"
	title.position = Vector2(50, 20)
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(0.8, 0.3, 1.0))
	panel.add_child(title)
	
	# Кнопки
	var btn_play = Button.new()
	btn_play.text = "НАЧАТЬ ИГРУ"
	btn_play.position = Vector2(50, 100)
	btn_play.size = Vector2(300, 60)
	btn_play.pressed.connect(func(): start_game())
	panel.add_child(btn_play)
	
	var btn_exit = Button.new()
	btn_exit.text = "ВЫХОД"
	btn_exit.position = Vector2(50, 180)
	btn_exit.size = Vector2(300, 60)
	btn_exit.pressed.connect(func(): get_tree().quit())
	panel.add_child(btn_exit)

func start_game():
	$MainMenu.queue_free()
	$Player.show()
	$Player.set_physics_process(true)
	$UI.show()
	$Player.get_node("Camera3D").current = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _process(delta):
	# Камера медленно крутится вокруг города
	if $MainMenu:
		menu_camera.look_at(Vector3(0, 0, 0))
		menu_camera.rotate_y(delta * 0.05)
	
	var player = get_tree().get_first_node_in_group("Player")
	if player and not $MainMenu:
		ui_label_money.text = "Деньги: " + str(player.money) + " Р"
		ui_label_health.text = "Здоровье: " + str(int(player.health))
		ui_label_wanted.text = "Розыск: " + str(player.wanted)
