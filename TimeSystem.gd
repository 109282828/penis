extends Node

var current_hour = 8
var day_count = 1
var time_accumulator = 0.0

signal time_changed(hour, day)

func _process(delta):
	# 1 минута реального времени = 1 игровой час
	time_accumulator += delta
	if time_accumulator >= 60.0:
		time_accumulator = 0.0
		current_hour += 1
		
		if current_hour >= 24:
			current_hour = 0
			day_count += 1
			
		time_changed.emit(current_hour, day_count)
		update_lighting()

func update_lighting():
	# Находим солнце на сцене и меняем свет
	var main = get_tree().current_scene
	var light = main.get_node_or_null("DirectionalLight3D")
	if light:
		if current_hour >= 20 or current_hour < 6:
			# Ночь
			light.light_energy = 0.1
			light.light_color = Color(0.2, 0.2, 0.4) # Синеватый
		else:
			# День
			light.light_energy = 1.0
			light.light_color = Color(1, 0.9, 0.8) # Желтоватый
