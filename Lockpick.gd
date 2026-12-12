extends CanvasLayer

var player_ref = null
var is_open = false
var pick_position = 0.0
var direction = 1.0
var speed = 150.0
var target_start = 0.0
var target_end = 0.0
var pick_ui: ColorRect
var target_ui: ColorRect

func _ready():
	player_ref = get_parent().get_node("Player")
	hide()
	
	var panel = Panel.new()
	panel.size = Vector2(400, 200)
	panel.position = Vector2(get_viewport().size.x / 2 - 200, get_viewport().size.y / 2 - 100)
	add_child(panel)
	
	var label = Label.new()
	label.text = "Нажми ПРОБЕЛ в зеленой зоне!"
	label.position = Vector2(100, 20)
	panel.add_child(label)
	
	# Зеленая зона (цель)
	target_ui = ColorRect.new()
	target_ui.color = Color(0, 1, 0, 0.5)
	target_ui.size = Vector2(50, 40)
	target_ui.position = Vector2(50, 100)
	panel.add_child(target_ui)
	
	# Белая полоска (отмычка)
	pick_ui = ColorRect.new()
	pick_ui.color = Color(1, 1, 1)
	pick_ui.size = Vector2(10, 50)
	pick_ui.position = Vector2(50, 95)
	panel.add_child(pick_ui)

func start_pick():
	is_open = true
	show()
	# Случайная позиция цели
	target_start = randf_range(100, 300)
	target_end = target_start + 50
	target_ui.position.x = target_start
	pick_position = 50.0
	direction = 1.0
	print("Начался взлом! Жми Пробел в зеленой зоне.")

func _process(delta):
	if is_open:
		pick_position += direction * speed * delta
		if pick_position >= 350 or pick_position <= 50:
			direction *= -1
		pick_ui.position.x = pick_position
		
		if Input.is_action_just_pressed("ui_accept"):
			if pick_position >= target_start and pick_position <= target_end:
				success()
			else:
				fail()

func success():
	is_open = false
	hide()
	print("Замок вскрыт!")
	player_ref.enter_apartment()

func fail():
	is_open = false
	hide()
	print("Отмычка сломалась! Тебя заметили.")
	player_ref.wanted += 1
