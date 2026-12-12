extends Node3D

func _ready():
	# Включаем мышь для взаимодействия с меню
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	print("Ты вошел в школу. Перед тобой три двери: Класс, Туалет, Директор.")

func _on_exit_pressed():
	# Возвращаем игрока на улицу
	print("Ты вышел из школы.")
	get_tree().change_scene_to_file("res://Main.tscn")
