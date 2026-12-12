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
	# Добавляем окружение (туман, свечение), чтобы можно было отключить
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
	# (Код генерации из прошлого сообщения)
	pass

func show_main_menu():
	# (Код меню из прошлого сообщения)
	pass

func start_game():
	$MainMenu.queue_free()
	$Player.show()
	$Player.set_physics_process(true)
	$UI.show()
	$Player.get_node("Camera3D").current = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
