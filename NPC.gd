extends CharacterBody3D

var health = 50
var is_mom = false

func _ready():
	# Если это мама (по имени), у нее свои параметры
	if name == "Mom":
		is_mom = true
		health = 100

func take_damage(amount):
	health -= amount
	print("Получен урон. Осталось здоровья: ", health)
	if health <= 0:
		die()

func die():
	print("NPC убит/без сознания")
	queue_free() # Удаляем объект из игры
