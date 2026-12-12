extends CanvasLayer

var is_open = false
var player_ref = null

func _ready():
	hide() # Телефон выключен при старте
	player_ref = get_parent().get_node("Player")
	
	# Создаем интерфейс телефона
	var panel = Panel.new()
	panel.size = Vector2(300, 400)
	panel.position = Vector2(get_viewport().size.x - 320, 50)
	panel.modulate = Color(0.1, 0.1, 0.1, 0.9) # Темный фон
	add_child(panel)
	
	var title = Label.new()
	title.text = "Смартфон"
	title.position = Vector2(100, 10)
	title.add_theme_font_size_override("font_size", 24)
	panel.add_child(title)
	
	# Кнопка "Вакансии"
	var btn_jobs = Button.new()
	btn_jobs.text = "Вакансии (Работа)"
	btn_jobs.position = Vector2(50, 60)
	btn_jobs.size = Vector2(200, 40)
	btn_jobs.pressed.connect(_on_jobs_pressed)
	panel.add_child(btn_jobs)

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_T:
		is_open = !is_open
		visible = is_open
		if is_open:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _on_jobs_pressed():
	# Меню вакансий
	var job_list = CanvasLayer.new()
	add_child(job_list)
	
	var panel = Panel.new()
	panel.size = Vector2(400, 300)
	panel.position = Vector2(get_viewport().size.x / 2 - 200, get_viewport().size.y / 2 - 150)
	job_list.add_child(panel)
	
	var title = Label.new()
	title.text = "Доступные вакансии:"
	title.position = Vector2(20, 20)
	panel.add_child(title)
	
	# Курьер (ЗП 100 в час)
	var btn_courier = Button.new()
	btn_courier.text = "Курьер (100 Р / час)"
	btn_courier.position = Vector2(20, 60)
	btn_courier.size = Vector2(360, 40)
	btn_courier.pressed.connect(func(): _accept_job("Курьер", 100))
	panel.add_child(btn_courier)
	
	# Программист (ЗП 500 в час)
	var btn_dev = Button.new()
	btn_dev.text = "Программист (500 Р / час)"
	btn_dev.position = Vector2(20, 110)
	btn_dev.size = Vector2(360, 40)
	btn_dev.pressed.connect(func(): _accept_job("Программист", 500))
	panel.add_child(btn_dev)

func _accept_job(job_name, salary):
	print("Ты устроился на работу: ", job_name, " с ЗП ", salary, " в час.")
	player_ref.current_job = job_name
	player_ref.job_salary = salary
	hide() # Закрываем телефон
	get_tree().get_first_node_in_group("job_list").queue_free() # Закрываем меню вакансий
