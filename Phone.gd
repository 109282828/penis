extends Node3D

var is_open = false
var player_ref = null
var phone_mesh: MeshInstance3D
var screen_ui: CanvasLayer

func _ready():
	player_ref = get_parent().get_node("Player")
	
	# Создаем 3D-модель телефона (просто черный куб)
	phone_mesh = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = Vector3(0.1, 0.2, 0.02)
	phone_mesh.mesh = mesh
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.1, 0.1, 0.1)
	phone_mesh.material_override = mat
	add_child(phone_mesh)
	
	# Крепим телефон к камере игрока (чтобы он был в руках)
	phone_mesh.position = Vector3(0.2, -0.2, -0.5)
	phone_mesh.rotation_degrees = Vector3(0, 20, 0)
	phone_mesh.visible = false # Скрыт, пока не достанем
	
	# Создаем UI экрана телефона
	screen_ui = CanvasLayer.new()
	screen_ui.visible = false
	add_child(screen_ui)
	
	# Создаем меню телефона
	var panel = Panel.new()
	panel.size = Vector2(400, 600)
	panel.position = Vector2(get_viewport().size.x / 2 - 200, get_viewport().size.y / 2 - 300)
	panel.modulate = Color(0.1, 0.1, 0.15, 0.95) # Темный фон
	screen_ui.add_child(panel)
	
	var title = Label.new()
	title.text = "Смартфон"
	title.position = Vector2(150, 20)
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(0.8, 0.4, 1.0)) # Фиолетовый
	panel.add_child(title)
	
	# Кнопка "Работа"
	var btn_jobs = Button.new()
	btn_jobs.text = "Вакансии"
	btn_jobs.position = Vector2(50, 100)
	btn_jobs.size = Vector2(300, 60)
	btn_jobs.pressed.connect(_on_jobs_pressed)
	panel.add_child(btn_jobs)
	
	# Кнопка "Закрыть"
	var btn_close = Button.new()
	btn_close.text = "Закрыть"
	btn_close.position = Vector2(50, 500)
	btn_close.size = Vector2(300, 50)
	btn_close.pressed.connect(_on_close_pressed)
	panel.add_child(btn_close)

func _input(event):
	# Открываем/закрываем телефон на кнопку T
	if event is InputEventKey and event.pressed and event.keycode == KEY_T:
		toggle_phone()

func toggle_phone():
	is_open = !is_open
	phone_mesh.visible = is_open
	screen_ui.visible = is_open
	
	if is_open:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _on_close_pressed():
	toggle_phone()

func _on_jobs_pressed():
	# Список работ
	var job_list = CanvasLayer.new()
	job_list.name = "JobList"
	add_child(job_list)
	
	var panel = Panel.new()
	panel.size = Vector2(400, 400)
	panel.position = Vector2(get_viewport().size.x / 2 - 200, get_viewport().size.y / 2 - 200)
	job_list.add_child(panel)
	
	# Курьер
	var btn_courier = Button.new()
	btn_courier.text = "Курьер (ЗП 100 Р/ч)"
	btn_courier.position = Vector2(50, 50)
	btn_courier.size = Vector2(300, 60)
	btn_courier.pressed.connect(func(): _accept_job("Курьер", 100))
	panel.add_child(btn_courier)
	
	# Программист
	var btn_dev = Button.new()
	btn_dev.text = "Программист (ЗП 300 Р/ч)"
	btn_dev.position = Vector2(50, 130)
	btn_dev.size = Vector2(300, 60)
	btn_dev.pressed.connect(func(): _accept_job("Программист", 300))
	panel.add_child(btn_dev)
	
	# Официант
	var btn_waiter = Button.new()
	btn_waiter.text = "Официант (ЗП 150 Р/ч)"
	btn_waiter.position = Vector2(50, 210)
	btn_waiter.size = Vector2(300, 60)
	btn_waiter.pressed.connect(func(): _accept_job("Официант", 150))
	panel.add_child(btn_waiter)

func _accept_job(job_name, salary):
	print("Ты устроился на работу: ", job_name)
	if player_ref:
		player_ref.current_job = job_name
		player_ref.job_salary = salary
	# Закрываем меню вакансий
	if has_node("JobList"):
		get_node("JobList").queue_free()
	toggle_phone()
