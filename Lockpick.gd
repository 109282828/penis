extends CanvasLayer

var player_ref = null
var target_angle = 0.0
var current_angle = 0.0
var is_open = false
var lock_panel: Control
var pick_ui: TextureRect

func _ready():
	player_ref = get_parent().get_node("Player")
	hide() # Скрыто при старте
	
	# Создаем UI замка
	lock_panel = Panel.new()
	lock_panel.size = Vector2(300, 300)
	lock_panel.position = Vector2(get_viewport().size.x / 2 - 150, get_viewport().size.y / 2 - 150)
	add_child(lock_panel)
	
	var label = Label.new()
	label.text = "Подбери отмычку!\nСтрелки Влево/Вправо"
	label.position = Vector2(50, 10)
	lock_panel.add_child(label)
	
	# Полоска с отмычкой
	pick_ui = TextureRect.new()
	pick_ui.size = Vector2(200, 10)
	pick_ui.position = Vector2(50, 150)
	pick_ui.modulate = Color(1, 1, 1)
	var rect = ColorRect.new() # Визуальная палка
	rect.color = Color(0.8, 0.8, 0.8)
	rect.size = Vector2(200, 10)
	pick_ui.add_child(rect)
	lock_panel.add_child(pick_ui)
	
	# Индикатор правильного угла
	var target_rect = ColorRect.new()
	target_rect.color = Color(0, 1, 0, 0.5) # Зеленый маркер
	target_rect.size = Vector2(20, 20)
	lock_panel.add_child(target_rect)
	target_rect.name = "TargetMarker"

func start_pick():
	is_open = true
	show()
	target_angle = randf_range(20, 180) # Случайный угол
	current_angle = 0.0
	pick_ui.position.x = 50
	get_node("Panel/TargetMarker").position = Vector2(50 + target_angle, 145)
	print("Начинай взлом! Используй стрелки, чтобы совместить отмычку с зеленым маркером.")

func _process(delta):
	if is_open:
		# Двигаем отмычку стрелками
		if Input.is_action_pressed("ui_right"):
			current_angle += 100 * delta
		if Input.is_action_pressed("ui_left"):
			current_angle -= 100 * delta
		
		current_angle = clamp(current_angle, 0, 200)
		pick_ui.position.x = 50 + current_angle
		
		# Проверка, попал ли в цель
		if abs(current_angle - target_angle) < 5.0:
			if Input.is_action_just_pressed("ui_accept"): # Enter или Пробел
				finish_pick(true)
		elif Input.is_action_just_pressed("ui_accept"):
			finish_pick(false)

func finish_pick(success):
	is_open = false
	hide()
	if success:
		print("Замок открыт! Ты заходишь в квартиру.")
		player_ref.enter_apartment()
	else:
		print("Отмычка сломалась! Попробуй еще раз.")
		player_ref.fail_lockpick()
