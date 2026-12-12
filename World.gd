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
	
	# Создаем систему школы
	school_system = Node.new()
	school_system.set_script(load("res://SchoolSystem.gd"))
	school_system.name = "SchoolSystem"
	add_child(school_system)
	
	# ГЕНЕРАЦИЯ ГОРОДА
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
	# (Код генерации 500 зданий из прошлого сообщения)
	pass

func _process(delta):
	if $MainMenu:
		menu_camera.look_at(Vector3(0, 0, 0))
		menu_camera.rotate_y(delta * 0.1)
	
	var player = $Player
	if player and not $MainMenu:
		ui_label_money.text = "Деньги: " + str(player.money) + " Р"
		# ... остальной UI ...

func show_main_menu():
	# (Код меню из прошлого сообщения)
	pass

func _on_single_player():
	$MainMenu.queue_free()
	$Player.show()
	$Player.set_physics_process(true)
	$UI.show()
	$Player.get_node("Camera3D").current = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
