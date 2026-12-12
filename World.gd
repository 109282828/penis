extends Node3D

var ui_label_money: Label
var ui_label_health: Label
var ui_label_wanted: Label
var menu_camera: Camera3D

func _ready():
	ui_label_money = $UI/MoneyLabel
	ui_label_health = $UI/HealthLabel
	ui_label_wanted = $UI/WantedLabel
	
	$UI.hide()
	$Player.hide()
	$Player.set_physics_process(false)
	
	setup_environment()
	generate_city()
	
	menu_camera = Camera3D.new()
	menu_camera.position = Vector3(0, 150, 150)
	add_child(menu_camera)
	menu_camera.current = true
	
	show_main_menu()

func setup_environment():
	var env = Environment.new()
	env.fog_enabled = true
	env.fog_light_color = Color(0.7, 0.7, 0.8)
	env.fog_density = 0.002
	env.glow_enabled = true
	env.glow_intensity = 0.8
	env.ssao_enabled = true
	
	var world_env = WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	add_child(world_env)

func generate_city():
	# Асфальт
	var floor_mesh = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(2000, 2000)
	floor_mesh.mesh = plane
	var floor_mat = StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.15, 0.15, 0.15)
	floor_mesh.material_override = floor_mat
	add_child(floor_mesh)
	
	# Дома
	for x in range(-500, 500, 50):
		for z in range(-500, 500, 50):
			if abs(x) < 50 and abs(z) < 50: continue
			
			var building = MeshInstance3D.new()
			var box = BoxMesh.new()
			var height = randf_range(20, 80)
			box.size = Vector3(randf_range(20, 30), height, randf_range(20, 30))
			building.mesh = box
			
			var mat = StandardMaterial3D.new()
			mat.albedo_color = Color(randf_range(0.2, 0.6), randf_range(0.2, 0.6), randf_range(0.2, 0.8))
			mat.emission_enabled = true
			mat.emission = Color(randf_range(0.0, 0.5), randf_range(0.0, 0.5), 1.0)
			mat.emission_energy_multiplier = 0.5
			building.material_override = mat
			
			building.position = Vector3(x, height / 2, z)
			add_child(building)
			
			var body = StaticBody3D.new()
			var col = CollisionShape3D.new()
			var shape = BoxShape3D.new()
			shape.size = box.size
			col.shape = shape
			body.add_child(col)
			building.add_child(body)

	# Фонари
	for i in range(100):
		var light = OmniLight3D.new()
		light.position = Vector3(randf_range(-500, 500), 20, randf_range(-500, 500))
		light.light_color = Color(randf_range(0.5, 1.0), 0.2, 1.0)
		light.light_energy = 10.0
		light.omni_range = 50.0
		add_child(light)

func show_main_menu():
	var menu = CanvasLayer.new()
	menu.name = "MainMenu"
	add_child(menu)
	
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.4)
	bg.size = get_viewport().size
	menu.add_child(bg)
	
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
	style.corner_radius_top_left = 15
	style.corner_radius_top_right = 15
	style.corner_radius_bottom_left = 15
	style.corner_radius_bottom_right = 15
	panel.add_theme_stylebox_override("panel", style)
	menu.add_child(panel)
	
	# НОВОЕ НАЗВАНИЕ
	var title = Label.new()
	title.text = "YOUNG HUSTLE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 50)
	title.size = Vector2(600, 100)
	title.add_theme_font_size_override("font_size", 72)
	title.add_theme_color_override("font_color", Color(0.8, 0.3, 1.0))
	panel.add_child(title)
	
	var subtitle = Label.new()
	subtitle.text = "СИМУЛЯТОР ЖИЗНИ"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.position = Vector2(0, 140)
	subtitle.size = Vector2(600, 50)
	subtitle.add_theme_font_size_override("font_size", 24)
	subtitle.add_theme_color_override("font_color", Color(1, 1, 1))
	panel.add_child(subtitle)
	
	var btn_play = Button.new()
	btn_play.text = "ОДИНОЧНАЯ ИГРА"
	btn_play.position = Vector2(150, 220)
	btn_play.size = Vector2(300, 60)
	btn_play.add_theme_font_size_override("font_size", 24)
	btn_play.pressed.connect(func(): start_game())
	panel.add_child(btn_play)
	
	var btn_multi = Button.new()
	btn_multi.text = "МУЛЬТИПЛЕЕР"
	btn_multi.position = Vector2(150, 300)
	btn_multi.size = Vector2(300, 60)
	btn_multi.add_theme_font_size_override("font_size", 24)
	btn_multi.pressed.connect(func(): print("Мультиплеер пока в разработке"))
	panel.add_child(btn_multi)

func start_game():
	$MainMenu.queue_free()
	$Player.show()
	$Player.set_physics_process(true)
	$UI.show()
	$Player.get_node("Camera3D").current = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _process(delta):
	if $MainMenu:
		var time = Time.get_ticks_msec() / 1000.0
		menu_camera.position = Vector3(sin(time * 0.2) * 200, 100, cos(time * 0.2) * 200)
		menu_camera.look_at(Vector3(0, 20, 0))
	
	var player = get_tree().get_first_node_in_group("Player")
	if player and not $MainMenu:
		ui_label_money.text = "Деньги: " + str(player.money) + " Р"
		ui_label_health.text = "Здоровье: " + str(int(player.health))
		ui_label_wanted.text = "Розыск: " + str(player.wanted)
