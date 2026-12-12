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
	
	# Показываем меню при запуске
	show_main_menu()

func show_main_menu():
	var menu = CanvasLayer.new()
	menu.name = "MainMenu"
	add_child(menu)
	
	var panel = Panel.new()
	panel.position = Vector2(get_viewport().size.x / 2 - 200, get_viewport().size.y / 2 - 150)
	panel.size = Vector2(400, 300)
	menu.add_child(panel)
	
	var title = Label.new()
	title.text = "NeroxLife"
	title.position = Vector2(150, 20)
	title.add_theme_font_size_override("font_size", 32)
	panel.add_child(title)
	
	var btn_single = Button.new()
	btn_single.text = "Одиночная игра"
	btn_single.position = Vector2(50, 80)
	btn_single.size = Vector2(300, 50)
	btn_single.pressed.connect(_on_single_player)
	panel.add_child(btn_single)
	
	var btn_host = Button.new()
	btn_host.text = "Создать комнату"
	btn_host.position = Vector2(50, 150)
	btn_host.size = Vector2(300, 50)
	btn_host.pressed.connect(_on_host_game)
	panel.add_child(btn_host)
	
	var btn_join = Button.new()
	btn_join.text = "Подключиться по коду"
	btn_join.position = Vector2(50, 220)
	btn_join.size = Vector2(300, 50)
	btn_join.pressed.connect(_on_join_game)
	panel.add_child(btn_join)

func _on_single_player():
	$MainMenu.queue_free()
	print("Одиночная игра запущена")

func _on_host_game():
	$MainMenu.queue_free()
	var room_code = str(randi_range(7000, 9000))
	print("Твоя комната создана! Код для друга: ", room_code)
	
	if peer.create_server(int(room_code), 2) == OK:
		multiplayer.multiplayer_peer = peer
	else:
		print("Ошибка создания сервера")

func _on_join_game():
	$MainMenu.queue_free()
	print("Введи код друга в консоли (пока не сделали UI для ввода)")

func _process(delta):
	var player = $Player
	if player and not $MainMenu:
		ui_label_money.text = "Деньги: " + str(player.money) + " Р"
		ui_label_health.text = "Здоровье: " + str(int(player.health))
		ui_label_hunger.text = "Голод: " + str(int(player.hunger))
		ui_label_food.text = "Еда: " + str(player.food) + " (F - съесть)"
		ui_label_grade.text = "Оценка: " + str(player.grade)
		ui_label_rep.text = "Репутация: " + str(player.reputation)
		
		if player.has_apartment:
			ui_label_apt.text = "Квартира: Есть"
		else:
			ui_label_apt.text = "Квартира: Нет"
			
		if player.has_gun:
			ui_label_weapon.text = "Оружие: Пистолет"
		elif player.has_weapon:
			ui_label_weapon.text = "Оружие: Бита"
		else:
			ui_label_weapon.text = "Оружие: Нет"
		
		if player.wanted > 0:
			ui_label_wanted.text = "РОЗЫСК: " + str(player.wanted)
			if not police_spawned:
				spawn_police()
			if player.wanted >= 5 and not helicopter_spawned:
				spawn_helicopter()
		else:
			ui_label_wanted.text = "Розыск: нет"
			if police_spawned:
				despawn_police()
			if helicopter_spawned:
				despawn_helicopter()

func spawn_police():
	if ResourceLoader.exists("res://Police.tscn"):
		var police_scene = load("res://Police.tscn")
		police_instance = police_scene.instantiate()
		police_instance.target = $Player
		police_instance.is_chasing = true
		police_instance.global_position = $Player.global_position + Vector3(15, 0, 15)
		add_child(police_instance)
		police_spawned = true

func despawn_police():
	if police_instance:
		police_instance.queue_free()
		police_instance = null
		police_spawned = false

func spawn_helicopter():
	var heli = Node3D.new()
	var mesh = MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	heli.add_child(mesh)
	heli.global_position = $Player.global_position + Vector3(0, 20, 0)
	heli.set_script(load("res://Helicopter.gd"))
	heli.target = $Player
	add_child(heli)
	helicopter_instance = heli
	helicopter_spawned = true
	print("Вертолет вызван!")

func despawn_helicopter():
	if helicopter_instance:
		helicopter_instance.queue_free()
		helicopter_instance = null
		helicopter_spawned = false
