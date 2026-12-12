extends Node3D

var ui_label_money: Label
var ui_label_health: Label
var ui_label_wanted: Label

func _ready():
	ui_label_money = $UI/MoneyLabel
	ui_label_health = $UI/HealthLabel
	ui_label_wanted = $UI/WantedLabel
	$UI.hide()
	$Player.hide()
	$Player.set_physics_process(false)
	show_main_menu()

func show_main_menu():
	var menu = CanvasLayer.new()
	menu.name = "MainMenu"
	add_child(menu)
	
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.8)
	bg.size = get_viewport().size
	menu.add_child(bg)
	
	# Одиночная игра
	var btn_single = Button.new()
	btn_single.text = "ОДИНОЧНАЯ ИГРА"
	btn_single.position = Vector2(get_viewport().size.x / 2 - 100, 200)
	btn_single.size = Vector2(200, 50)
	btn_single.pressed.connect(func(): start_game())
	menu.add_child(btn_single)
	
	# Создать комнату
	var btn_host = Button.new()
	btn_host.text = "СОЗДАТЬ КОМНАТУ"
	btn_host.position = Vector2(get_viewport().size.x / 2 - 100, 280)
	btn_host.size = Vector2(200, 50)
	btn_host.pressed.connect(func(): 
		var mm = Node.new()
		mm.set_script(load("res://MultiplayerManager.gd"))
		mm.name = "MultiplayerManager"
		add_child(mm)
		mm.host_game()
	)
	menu.add_child(btn_host)
	
	# Подключиться по коду
	var btn_join = Button.new()
	btn_join.text = "ПОДКЛЮЧИТЬСЯ"
	btn_join.position = Vector2(get_viewport().size.x / 2 - 100, 360)
	btn_join.size = Vector2(200, 50)
	btn_join.pressed.connect(func(): 
		var code_input = LineEdit.new()
		code_input.placeholder_text = "Введи 4-значный код"
		code_input.position = Vector2(get_viewport().size.x / 2 - 100, 450)
		code_input.size = Vector2(200, 40)
		menu.add_child(code_input)
		
		var btn_connect = Button.new()
		btn_connect.text = "Войти в комнату"
		btn_connect.position = Vector2(get_viewport().size.x / 2 - 100, 500)
		btn_connect.size = Vector2(200, 40)
		btn_connect.pressed.connect(func():
			var mm = Node.new()
			mm.set_script(load("res://MultiplayerManager.gd"))
			mm.name = "MultiplayerManager"
			add_child(mm)
			mm.join_game(code_input.text)
		)
		menu.add_child(btn_connect)
	)
	menu.add_child(btn_join)

func start_game():
	$MainMenu.queue_free()
	$Player.show()
	$Player.set_physics_process(true)
	$UI.show()
	$Player.get_node("Camera3D").current = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func show_room_code(code: String):
	var menu = get_node_or_null("MainMenu")
	if menu:
		var label = Label.new()
		label.text = "КОД КОМНАТЫ: " + code
		label.position = Vector2(get_viewport().size.x / 2 - 100, 420)
		label.add_theme_font_size_override("font_size", 32)
		label.add_theme_color_override("font_color", Color(0, 1, 0))
		menu.add_child(label)

func _process(delta):
	var player = get_tree().get_first_node_in_group("Player")
	if player and not $MainMenu:
		ui_label_money.text = "Деньги: " + str(player.money) + " Р"
		ui_label_health.text = "Здоровье: " + str(int(player.health))
		ui_label_wanted.text = "Розыск: " + str(player.wanted)
