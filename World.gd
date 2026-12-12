extends Node3D

var ui_label_money: Label
var ui_label_health: Label
var ui_label_wanted: Label
var ui_label_weapon: Label

var police_spawned = false
var police_instance = null
var patrol_cars = []
var sun_light: DirectionalLight3D
var world_env: WorldEnvironment

# ИГРОВОЕ ВРЕМЯ
var game_time = 8.0 # Начинаем в 8 утра
var is_night = false
var time_speed = 1.0 # 1 минута реала = 1 час игры

func _ready():
	ui_label_money = $UI/MoneyLabel
	ui_label_health = $UI/HealthLabel
	ui_label_wanted = $UI/WantedLabel
	ui_label_weapon = $UI/WeaponLabel
	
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
	sky_mat.sky_horizon_color = Color(0.8, 0.6, 0.4)
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	world_env.environment = env
	add_child(world_env)

func _process(delta):
	# ИГРОВОЕ ВРЕМЯ
	game_time += delta * time_speed
	if game_time >= 24.0:
		game_time = 0.0
	
	# СМЕНА ДНЯ И НОЧИ
	if game_time >= 23.0 or game_time < 6.0:
		if not is_night:
			is_night = true
			sun_light.light_energy = 0.1 # Темно
			world_env.environment.background_color = Color(0.05, 0.05, 0.1) # Ночное небо
			world_env.environment.ambient_light_color = Color(0.1, 0.1, 0.2)
			print("Наступила НОЧЬ. Комендантский час.")
			spawn_patrols() # Спавним полицию
	else:
		if is_night:
			is_night = false
			sun_light.light_energy = 1.0 # День
			world_env.environment.background_color = Color(0.2, 0.4, 0.8)
			world_env.environment.ambient_light_color = Color(1, 1, 1)
			print("Наступило УТРО.")
			despawn_patrols()
	
	var player = $Player
	if player and not $MainMenu:
		ui_label_money.text = "Деньги: " + str(player.money) + " Р"
		ui_label_health.text = "Здоровье: " + str(int(player.health))
		ui_label_wanted.text = "Розыск: " + str(player.wanted)
		
		# Если игрок на улице ночью, розыск растет
		if is_night and not player.in_house:
			player.wanted = max(player.wanted, 1) # Минимум 1 розыск ночью

func spawn_patrols():
	# Спавним 3 полицейские машины, которые катаются
	for i in range(3):
		var police = CharacterBody3D.new()
		police.set_script(load("res://Police.gd"))
		police.target = $Player
		police.is_patrol = true # Включаем режим патруля
		police.global_position = Vector3(randf_range(-100, 100), 0, randf_range(-100, 100))
		add_child(police)
		patrol_cars.append(police)
	print("Полицейские патрули выехали на улицы.")

func despawn_patrols():
	for p in patrol_cars:
		p.queue_free()
	patrol_cars.clear()

# ОСТАЛЬНЫЕ ФУНКЦИИ (МЕНЮ И Т.Д.)
func show_main_menu():
	pass

func _on_single_player():
	$MainMenu.queue_free()
	$Player.show()
	$Player.set_physics_process(true)
	$UI.show()
	$Player.get_node("Camera3D").current = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
