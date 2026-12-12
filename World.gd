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
	
	# НАСТРОЙКА ОКРУЖЕНИЯ
	setup_environment()
	$UI.hide()
	$Player.hide()
	$Player.set_physics_process(false)
	
	show_main_menu()

func setup_environment():
	var env = Environment.new()
	var sky = Sky.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.2, 0.4, 0.8)
	sky_mat.sky_horizon_color = Color(0.8, 0.6, 0.4)
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.fog_enabled = true
	env.fog_light_color = Color(0.7, 0.7, 0.8)
	env.fog_density = 0.002
	
	var world_env = WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

func _process(delta):
	var player = $Player
	if player and not $MainMenu:
		ui_label_money.text = "Деньги: " + str(player.money) + " Р"
		ui_label_health.text = "Здоровье: " + str(int(player.health))
		ui_label_wanted.text = "РОЗЫСК: " + str(player.wanted)
		ui_label_weapon.text = "Оружие: " + ("Пистолет" if player.has_gun else ("Бита" if player.has_weapon else "Нет"))
		
		# СПАВН ПОЛИЦИИ
		if player.wanted > 0 and not player.in_jail:
			if not police_spawned:
				spawn_police(player)
		else:
			if police_spawned:
				despawn_police()

func spawn_police(player):
	if ResourceLoader.exists("res://Police.tscn"):
		var police_scene = load("res://Police.tscn")
		police_instance = police_scene.instantiate()
		police_instance.target = player
		police_instance.is_chasing = true
		# Спавним недалеко от игрока
		police_instance.global_position = player.global_position + Vector3(20, 0, 20)
		add_child(police_instance)
		police_spawned = true
		print("ПОЛИЦИЯ ВЫЕХАЛА НА ПОИСКИ!")

func despawn_police():
	if police_instance:
		police_instance.queue_free()
		police_instance = null
		police_spawned = false

func show_main_menu():
	# (Код меню из прошлых сообщений)
	pass

func _on_single_player():
	$MainMenu.queue_free()
	$Player.show()
	$Player.set_physics_process(true)
	$UI.show()
	$Player.get_node("Camera3D").current = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
