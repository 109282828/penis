extends Node3D

var ui_label_money: Label
var ui_label_health: Label
var ui_label_wanted: Label
var sun_light: DirectionalLight3D
var world_env: WorldEnvironment

var game_time = 8.0 # 8 утра
var is_night = false
var time_speed = 1.0 # 1 минута = 1 час

var patrol_cars = []

func _ready():
	ui_label_money = $UI/MoneyLabel
	ui_label_health = $UI/HealthLabel
	ui_label_wanted = $UI/WantedLabel
	sun_light = $DirectionalLight3D
	
	setup_environment()
	$UI.hide()
	$Player.hide()
	$Player.set_physics_process(false)
	
	show_main_menu()

func setup_environment():
	world_env = WorldEnvironment.new()
	var env = Environment.new()
	var sky = Sky.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.2, 0.4, 0.8)
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	world_env.environment = env
	add_child(world_env)

func _process(delta):
	# Время
	game_time += delta * time_speed
	if game_time >= 24.0: game_time = 0.0
	
	# Ночь
	if game_time >= 22.0 or game_time < 6.0:
		if not is_night:
			is_night = true
			sun_light.light_energy = 0.1
			world_env.environment.background_color = Color(0.05, 0.05, 0.1)
			spawn_patrols()
	else:
		if is_night:
			is_night = false
			sun_light.light_energy = 1.0
			world_env.environment.background_color = Color(0.2, 0.4, 0.8)
			despawn_patrols()
	
	var player = $Player
	if player and not $MainMenu:
		ui_label_money.text = "Деньги: " + str(player.money) + " Р"
		ui_label_health.text = "Здоровье: " + str(int(player.health))
		ui_label_wanted.text = "Розыск: " + str(player.wanted)

func spawn_patrols():
	for i in range(3):
		var police = CharacterBody3D.new()
		police.set_script(load("res://Police.gd"))
		police.target = $Player
		police.is_patrol = true
		police.global_position = Vector3(randf_range(-100, 100), 0, randf_range(-100, 100))
		add_child(police)
		patrol_cars.append(police)

func despawn_patrols():
	for p in patrol_cars:
		p.queue_free()
	patrol_cars.clear()

func show_main_menu():
	var menu = CanvasLayer.new()
	menu.name = "MainMenu"
	add_child(menu)
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.6)
	bg.size = get_viewport().size
	menu.add_child(bg)
	
	var btn_single = Button.new()
	btn_single.text = "НАЧАТЬ ИГРУ"
	btn_single.position = Vector2(get_viewport().size.x / 2 - 100, get_viewport().size.y / 2)
	btn_single.size = Vector2(200, 50)
	btn_single.pressed.connect(_on_single_player)
	menu.add_child(btn_single)

func _on_single_player():
	$MainMenu.queue_free()
	$Player.show()
	$Player.set_physics_process(true)
	$UI.show()
	$Player.get_node("Camera3D").current = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
