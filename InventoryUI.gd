extends CanvasLayer

var slots = []
var current_slot = 0

func _ready():
	# Создаем хотбар
	var hbox = HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hbox.position = Vector2(get_viewport().size.x / 2 - 250, get_viewport().size.y - 100)
	hbox.add_theme_constant_override("separation", 10)
	add_child(hbox)
	
	# Создаем 5 слотов
	for i in range(5):
		var panel = Panel.new()
		panel.custom_minimum_size = Vector2(80, 80)
		
		# Подсветка активного слота
		if i == current_slot:
			panel.modulate = Color(1, 1, 1, 1) # Яркий
		else:
			panel.modulate = Color(0.5, 0.5, 0.5, 0.7) # Тусклый
			
		var label = Label.new()
		label.name = "Label"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.size = Vector2(80, 80)
		
		# Заполняем слоты
		if i == 0:
			label.text = "Кулаки\n(ЛКМ)"
		elif i == 1:
			label.text = "Сигареты\n(Беск.)"
		else:
			label.text = "Пусто"
			
		panel.add_child(label)
		hbox.add_child(panel)
		slots.append(panel)

func _unhandled_input(event):
	if event is InputEventKey and event.pressed:
		# Переключение слотов цифрами 1-5
		if event.keycode == KEY_1: switch_slot(0)
		elif event.keycode == KEY_2: switch_slot(1)
		elif event.keycode == KEY_3: switch_slot(2)
		elif event.keycode == KEY_4: switch_slot(3)
		elif event.keycode == KEY_5: switch_slot(4)

func switch_slot(index):
	current_slot = index
	# Обновляем визуал
	for i in range(slots.size()):
		if i == current_slot:
			slots[i].modulate = Color(1, 1, 1, 1)
		else:
			slots[i].modulate = Color(0.5, 0.5, 0.5, 0.7)
	print("Выбран слот: ", index + 1)
