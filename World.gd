extends Node3D

var money = 500
var wanted = 0
var in_jail = false

func _ready():
	print("NeroxLife запущена")

func _process(delta):
	if in_jail:
		return
	# Логика взаимодействия с машиной (если рядом)
	# Для простоты: нажатие E при близости к машине
	if Input.is_action_just_pressed("interact"):
		var car = get_node("Car")
		var player = get_node("Player")
		if player.global_position.distance_to(car.global_position) < 3.0:
			steal_car()

func steal_car():
	if in_jail: return
	wanted = 3
	print("Ты угнал машину! Полиция в пути.")
	# Через 5 секунд арест
	await get_tree().create_timer(5.0).timeout
	if wanted > 0 and not in_jail:
		go_to_jail()

func go_to_jail():
	in_jail = true
	print("ТЫ В ТЮРЬМЕ. Штраф 1000Р")
	money -= 1000
	if money < 0: money = 0
	await get_tree().create_timer(2.0).timeout
	in_jail = false
	print("Ты вышел из тюрьмы. Деньги: ", money)
