extends CanvasLayer

var player_ref = null
var map_texture: TextureRect
var health_bar: ProgressBar
var hunger_bar: ProgressBar

func _ready():
	player_ref = get_parent()
	
	# --- МИНИ-КАРТА (Круглая) ---
	var map_bg = Panel.new()
	map_bg.position = Vector2(20, get_viewport().size.y - 220)
	map_bg.size = Vector2(200, 200)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.6)
	style.corner_radius_top_left = 100
	style.corner_radius_top_right = 100
	style.corner_radius_bottom_left = 100
	style.corner_radius_bottom_right = 100
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(1, 1, 1, 0.5)
	map_bg.add_theme_stylebox_override("panel", style)
	add_child(map_bg)
	
	# Имитация карты (пока просто серый круг с прицелом)
	var map_center = ColorRect.new()
	map_center.color = Color(0.2, 0.2, 0.3, 0.8)
	map_center.position = Vector2(50, 50)
	map_center.size = Vector2(100, 100)
	# В реальности тут нужен SubViewport с камерой сверху, но для простоты сделаем заглушку
	map_bg.add_child(map_center)
	
	# --- ХП и ГОЛОД (Дуги) ---
	var vbox = VBoxContainer.new()
	vbox.position = Vector2(240, get_viewport().size.y - 200)
	add_child(vbox)
	
	var hp_label = Label.new()
	hp_label.text = "HP"
	hp_label.add_theme_color_override("font_color", Color(1, 0.2, 0.2))
	vbox.add_child(hp_label)
	
	health_bar = ProgressBar.new()
	health_bar.max_value = 100
	health_bar.value = 100
	health_bar.custom_minimum_size = Vector2(200, 30)
	vbox.add_child(health_bar)
	
	var hunger_label = Label.new()
	hunger_label.text = "Голод"
	hunger_label.add_theme_color_override("font_color", Color(1, 0.8, 0.2))
	vbox.add_child(hunger_label)
	
	hunger_bar = ProgressBar.new()
	hunger_bar.max_value = 100
	hunger_bar.value = 100
	hunger_bar.custom_minimum_size = Vector2(200, 30)
	vbox.add_child(hunger_bar)

func _process(delta):
	if player_ref:
		health_bar.value = player_ref.health
		hunger_bar.value = player_ref.hunger
