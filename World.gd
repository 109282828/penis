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

# --- СЕТЬ ---
var peer = ENetMultiplayerPeer.new()
var is_host = false
var room_code = ""

func _ready():
	# Подключаем UI
	ui_label_money = $UI/MoneyLabel
	ui_label_health = $UI/HealthLabel
	ui_label_hunger = $UI/HungerLabel
	ui_label_food = $UI/FoodLabel
	ui_label_grade = $UI/GradeLabel
	ui_label_wanted = $UI/WantedLabel
	ui_label_rep = $UI/RepLabel
	ui_label_apt = $UI/AptLabel
	ui_label_weapon = $UI/WeaponLabel
	
	# Показываем меню (Одиночная / Мультиплеер)
	show_main_menu()

func show_main_menu():
	# Создаем меню программно
	var menu = CanvasLayer.new()
	menu.name = "MainMenu"
	add_child(menu)
	
	var panel = Panel.new()
	panel.position = Vector2(500, 300)
	panel.size = Vector2(400, 300)
	menu.add_child(panel)
	
	var btn_single = Button.new()
	btn_single.text = "Одиночная игра"
	btn_single.position = Vector2(50, 50)
	btn_single.size = Vector2(300, 50)
	btn_single.pressed.connect(_on_single_player)
	panel.add_child(btn_single)
	
	var btn_host = Button.new()
	btn_host.text = "Создать комнату (Мультиплеер)"
	btn_host.position = Vector2(50, 120)
	btn_host.size = Vector2(300, 50)
	btn_host.pressed.connect(_on_host_game)
	panel.add_child(btn_host)
	
	var btn_join = Button.new()
	btn_join.text = "Подключиться по коду"
	btn_join.position = Vector2(50, 190)
	btn_join.size = Vector2(300, 50)
	btn_join.pressed.connect(_on_join_game)
	panel.add_child(btn_join)

func _on_single_player():
	$MainMenu.queue_free()
	print("Одиночная игра запущена")

func _on_host_game():
	$MainMenu.queue_free()
	is_host = true
	# Генерируем случайный код комнаты (порт от 7000 до 9000)
	room_code = str(randi_range(7000, 9000))
	print("Твоя комната создана! Код: ", room_code)
	
	peer.create_server(int(room_code), 2) # Макс 2 игрока
	multiplayer.multiplayer_peer = peer
	# Спавним второго игрока
	spawn_player(multiplayer.get_unique_id())

func _on_join_game():
	# Для теста просто просим ввести код в консоль
	print("Введи код комнаты (пока в консоли): ")
	# В реальности тут должен быть UI Input
	# peer.create_client("IP_ДРУГА", int(room_code))
	# multiplayer.multiplayer_peer = peer

func spawn_player(id):
	# Тут логика спавна игрока по ID
	pass

# --- ОСТАЛЬНОЙ КОД (ОБНОВЛЕНИЕ UI, ПОЛИЦИЯ) ---
func _process(delta):
	var player = $Player
	if player:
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
		else:
			ui_label_wanted.text = "Розыск: нет"
			if police_spawned:
				despawn_police()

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
