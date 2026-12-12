extends CanvasLayer

var is_paused = false
var is_low_pc = false
var player_ref = null

func _ready():
	player_ref = get_parent()
	hide() # Скрыто по умолчанию
	process_mode = Node.PROCESS_MODE_ALWAYS # Работает даже на паузе

func _input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		toggle_pause()

func toggle_pause():
	is_paused = !is_paused
	visible = is_paused
	
	if is_paused:
		get_tree().paused = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		show_menu()
	else:
		get_tree().paused = false
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		if has_node("PauseUI"):
			get_node("PauseUI").queue_free()

func show_menu():
	var ui = Control.new()
	ui.name = "PauseUI"
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ui)
	
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.7)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(bg)
	
	var panel = VBoxContainer.new()
	panel.position = Vector2(get_viewport().size.x / 2 - 150, get_viewport().size.y / 2 - 150)
	panel.custom_minimum_size = Vector2(300, 300)
	ui.add_child(panel)
	
	var title = Label.new()
	title.text = "ПАУЗА"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	panel.add_child(title)
	
	# Кнопка продолжить
	var btn_resume = Button.new()
	btn_resume.text = "ПРОДОЛЖИТЬ"
	btn_resume.custom_minimum_size = Vector2(300, 50)
	btn_resume.pressed.connect(toggle_pause)
	panel.add_child(btn_resume)
	
	# Кнопка "Для слабых ПК"
	var btn_low = Button.new()
	btn_low.text = "ДЛЯ СЛАБЫХ ПК: " + ("ВКЛ" if is_low_pc else "ВЫКЛ")
	btn_low.custom_minimum_size = Vector2(300, 50)
	btn_low.pressed.connect(toggle_low_pc)
	panel.add_child(btn_low)
	
	# Кнопка выхода
	var btn_exit = Button.new()
	btn_exit.text = "ВЫЙТИ ИЗ ИГРЫ"
	btn_exit.custom_minimum_size = Vector2(300, 50)
	btn_exit.pressed.connect(func(): get_tree().quit())
	panel.add_child(btn_exit)

func toggle_low_pc():
	is_low_pc = !is_low_pc
	print("Режим слабых ПК: ", is_low_pc)
	
	# Применяем настройки
	var main = get_tree().current_scene
	
	# Отключаем тени
	if main.has_node("DirectionalLight3D"):
		var light = main.get_node("DirectionalLight3D")
		light.shadow_enabled = not is_low_pc
	
	# Отключаем SSAO (Ambient Occlusion) и Glow в окружении
	if main.has_node("WorldEnvironment"):
		var env = main.get_node("WorldEnvironment").environment
		env.ssao_enabled = not is_low_pc
		env.glow_enabled = not is_low_pc
		env.fog_enabled = not is_low_pc
	
	# Меняем текст на кнопке
	show_menu() # Перерисовываем меню
