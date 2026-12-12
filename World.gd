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
	
	# Создаем камеру для меню
	menu_camera = Camera3D.new()
	menu_camera.position = Vector3(100, 200, 300)
	add_child(menu_camera)
	menu_camera.current = true
	
	show_main_menu()

func _process(delta):
	if $MainMenu:
		menu_camera.look_at(Vector3(0, 0, 0))
		menu_camera.rotate_y(delta * 0.1)
	
	var player = $Player
	if player and not $MainMenu:
		ui_label_money.text = "Деньги: " + str(player.money) + " Р"
		ui_label_health.text = "Здоровье: " + str(int(player.health))
		ui_label_wanted.text = "Розыск: " + str(player.wanted)

func show_main_menu():
	var menu = CanvasLayer.new()
	menu.name = "MainMenu"
	add_child(menu)
	
	var bg = ColorRect.new()
	bg.color = Color(0.1, 0.05, 0.15, 0.8) # Фиолетовый полупрозрачный фон
	bg.size = get_viewport().size
	menu.add_child(bg)
	
	var title = Label.new()
	title.text = "NEROX LIFE"
	title.position = Vector2(get_viewport().size.x / 2 - 200, 100)
	title.add_theme_font_size_override("font_size", 72)
	title.add_theme_color_override("font_color", Color(0.8, 0.3, 1.0)) # Неоновый фиолетовый
	menu.add_child(title)
	
	var btn_single = Button.new()
	btn_single.text = "ОДИНОЧНАЯ ИГРА"
	btn_single.position = Vector2(get_viewport().size.x / 2 - 150, 300)
	btn_single.size = Vector2(300, 60)
	btn_single.pressed.connect(_on_single_player)
	menu.add_child(btn_single)
	
	var btn_host = Button.new()
	btn_host.text = "СОЗДАТЬ КОМНАТУ (Мультиплеер)"
	btn_host.position = Vector2(get_viewport().size.x / 2 - 150, 380)
	btn_host.size = Vector2(300, 60)
	btn_host.pressed.connect(_on_host_game)
	menu.add_child(btn_host)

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
