extends CanvasLayer

var health_bar: ProgressBar
var hunger_bar: ProgressBar
var player_ref = null

func _ready():
	player_ref = get_parent()
	
	# Создаем контейнер
	var vbox = VBoxContainer.new()
	vbox.position = Vector2(20, get_viewport().size.y - 150)
	vbox.custom_minimum_size = Vector2(200, 100)
	add_child(vbox)
	
	# Полоска здоровья
	var h_label = Label.new()
	h_label.text = "Здоровье"
	h_label.add_theme_color_override("font_color", Color(1, 0.2, 0.2))
	vbox.add_child(h_label)
	
	health_bar = ProgressBar.new()
	health_bar.max_value = 100
	health_bar.value = 100
	health_bar.custom_minimum_size = Vector2(200, 20)
	vbox.add_child(health_bar)
	
	# Полоска голода
	var f_label = Label.new()
	f_label.text = "Голод"
	f_label.add_theme_color_override("font_color", Color(1, 0.8, 0.2))
	vbox.add_child(f_label)
	
	hunger_bar = ProgressBar.new()
	hunger_bar.max_value = 100
	hunger_bar.value = 100
	hunger_bar.custom_minimum_size = Vector2(200, 20)
	vbox.add_child(hunger_bar)

func _process(delta):
	if player_ref:
		health_bar.value = player_ref.health
		hunger_bar.value = player_ref.hunger
