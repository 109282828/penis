extends Node3D

var ui_label_money: Label
var ui_label_health: Label
var lesson_timer = 0.0
var bell_rung = false

func _ready():
	ui_label_money = $UI/MoneyLabel
	$UI.hide()
	$Player.hide()
	$Player.set_physics_process(false)
	show_main_menu()

func _process(delta):
	var player = $Player
	if player and not $MainMenu:
		ui_label_money.text = "Деньги: " + str(player.money) + " Р"
		
		# Логика урока (если игрок в классе)
		if player.in_class:
			if not bell_rung:
				print("=== ЗВОНОК! У тебя 20 секунд, чтобы сесть за парту! ===")
				bell_rung = true
				lesson_timer = 20.0 # 20 секунд на посадку
			
			if lesson_timer > 0:
				lesson_timer -= delta
				if lesson_timer <= 0 and not player.is_seated:
					print("Ты не успел сесть! Учитель вызвал маму.")
					player.wanted = 1
			
		# Логика полиции и мамы
		if player.wanted > 0:
			if not $Police:
				spawn_police()

func show_main_menu():
	# Создаем красивое меню
	var menu = CanvasLayer.new()
	menu.name = "MainMenu"
	add_child(menu)
	
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.7)
	bg.size = get_viewport().size
	menu.add_child(bg)
	
	var panel = VBoxContainer.new()
	panel.position = Vector2(get_viewport().size.x / 2 - 150, get_viewport().size.y / 2 - 100)
	menu.add_child(panel)
	
	var title = Label.new()
	title.text = "NeroxLife"
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(0.6, 0.3, 0.9))
	panel.add_child(title)
	
	var btn_single = Button.new()
	btn_single.text = "ОДИНОЧНАЯ ИГРА"
	btn_single.pressed.connect(_on_single_player)
	panel.add_child(btn_single)
	
	var btn_host = Button.new()
	btn_host.text = "СОЗДАТЬ КОМНАТУ (Мультиплеер)"
	btn_host.pressed.connect(_on_host_game)
	panel.add_child(btn_host)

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

func spawn_police():
	var police_scene = load("res://Police.tscn")
	var police = police_scene.instantiate()
	police.name = "Police"
	police.target = $Player
	add_child(police)
