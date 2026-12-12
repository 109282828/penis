extends Node3D

var is_open = false
var player_ref = null

func _ready():
	player_ref = get_parent()

func _input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_T:
		toggle_phone()

func toggle_phone():
	is_open = !is_open
	if is_open:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		show_phone_menu()
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		if has_node("PhoneUI"):
			get_node("PhoneUI").queue_free()

func show_phone_menu():
	var ui = CanvasLayer.new()
	ui.name = "PhoneUI"
	add_child(ui)
	
	var panel = Panel.new()
	panel.size = Vector2(400, 600)
	panel.position = Vector2(get_viewport().size.x / 2 - 200, get_viewport().size.y / 2 - 300)
	ui.add_child(panel)
	
	var title = Label.new()
	title.text = "Смартфон"
	title.position = Vector2(150, 20)
	title.add_theme_font_size_override("font_size", 32)
	panel.add_child(title)
	
	# Кнопка курьер
	var btn1 = Button.new()
	btn1.text = "Курьер (500 Р/ч)"
	btn1.position = Vector2(50, 100)
	btn1.size = Vector2(300, 60)
	btn1.pressed.connect(func(): set_job("Курьер", 500))
	panel.add_child(btn1)
	
	# Кнопка программист
	var btn2 = Button.new()
	btn2.text = "Программист (1000 Р/ч)"
	btn2.position = Vector2(50, 180)
	btn2.size = Vector2(300, 60)
	btn2.pressed.connect(func(): set_job("Программист", 1000))
	panel.add_child(btn2)

func set_job(job_name, salary):
	player_ref.current_job = job_name
	player_ref.job_salary = salary
	print("Ты устроился на работу: ", job_name)
	toggle_phone()
