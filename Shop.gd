extends StaticBody3D

func interact(player):
	# Вызывается, когда игрок жмет F на магазине
	if player.money >= 100:
		player.money -= 100
		player.hunger = min(100, player.hunger + 30)
		print("Ты купил еду за 100 Р. Голод восстановлен.")
	else:
		print("Не хватает денег на еду!")
