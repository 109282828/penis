extends CanvasLayer

var is_open = false
var player_ref = null
var phone_ui: Panel

func _ready():
	player_ref = get_parent()
	visible = false
	
	phone_ui = Panel.new()
	phone_ui.size = Vector2(400, 600)
	phone_ui.position = Vector2(get_viewport().size.x / 2 - 200, get_viewport().size.y / 2 - 300)
	phone_ui.modulate = Color(0.1, 0.1, 0.15, 0.95)
	add_child(phone_ui)
	
	var title = Label.new()
	title.text = "Смартфон"
	title.position = Vector2(150, 20)
	title.add_theme_font_size_override("font_size", 32)
	phone_ui.add_child(title)
	
	# Кнопка вакансий
	var btn_job = Button.new()
	btn_job.text = "Курьер (500 Р/ч)"
	btn_job.position = Vector2(50, 100)
	btn_job.size = Vector2(300, 60)
	btn_job.pressed.connect(func():
		player_ref.job_system.start_job("Курьер", 500)
		close_phone()
	)
	phone_ui.add_child(btn_job)

func _input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_T:
		is_open = !is_open
		visible = is_open
		if is_open:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func close_phone():
	is_open = false
	visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
