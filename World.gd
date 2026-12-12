extends Node3D

var ui_label_money: Label
var ui_label_health: Label
var ui_label_wanted: Label

func _ready():
	ui_label_money = $UI/MoneyLabel
	ui_label_health = $UI/HealthLabel
	ui_label_wanted = $UI/WantedLabel
	$UI.hide()
	show_main_menu()

func show_main_menu():
	var menu = CanvasLayer.new()
	menu.name = "MainMenu"
	add_child(menu)
	
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.8)
	bg.size = get_viewport().size
	menu.add_child(bg)
	
	# Одиночная
	var btn_single = Button.new()
	btn_single.text = "ОДИНОЧНАЯ ИГРА"
	btn_single.position = Vector2(get_viewport().size.x / 2 - 100, 200)
	btn_single.size = Vector2(200, 50)
	btn_single.pressed.connect(func(): 
		$MainMenu.queue_free()
		$UI.show()
	)
	menu.add_child(btn_single)
	
	# Создать комнату
	var btn_host = Button.new()
	btn_host.text = "СОЗДАТЬ КОМНАТУ (Хост)"
	btn_host.position = Vector2(get_viewport().size.x / 2 - 100, 280)
	btn_host.size = Vector2(200, 50)
	btn_host.pressed.connect(func(): 
		var mm = Node.new()
		mm.set_script(load("res://MultiplayerManager.gd"))
		mm.name = "MultiplayerManager"
		add_child(mm)
		mm.host_game(7777) # Фиксированный порт для теста
		$MainMenu.queue_free()
		$UI.show()
	)
	menu.add_child(btn_host)
	
	# Подключиться
	var btn_join = Button.new()
	btn_join.text = "ПОДКЛЮЧИТЬСЯ (Ввод IP)"
	btn_join.position = Vector2(get_viewport().size.x / 2 - 100, 360)
	btn_join.size = Vector2(200, 50)
	btn_join.pressed.connect(func(): 
		var ip_input = LineEdit.new()
		ip_input.placeholder_text = "Введите IP хоста"
		ip_input.position = Vector2(get_viewport().size.x / 2 - 100, 420)
		ip_input.size = Vector2(200, 40)
		menu.add_child(ip_input)
		
		var btn_connect = Button.new()
		btn_connect.text = "Подключиться"
		btn_connect.position = Vector2(get_viewport().size.x / 2 - 100, 470)
		btn_connect.size = Vector2(200, 40)
		btn_connect.pressed.connect(func():
			var mm = Node.new()
			mm.set_script(load("res://MultiplayerManager.gd"))
			mm.name = "MultiplayerManager"
			add_child(mm)
			mm.join_game(ip_input.text, 7777)
			$MainMenu.queue_free()
			$UI.show()
		)
		menu.add_child(btn_connect)
	)
	menu.add_child(btn_join)

func _process(delta):
	var player = get_tree().get_first_node_in_group("Player")
	if player and not $MainMenu:
		ui_label_money.text = "Деньги: " + str(player.money) + " Р"
