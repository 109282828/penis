extends StaticBody3D

var player_ref = null
const BRIBE_PRICE = 5000 # Взятка (в игре)

func _ready():
	player_ref = get_parent().get_parent().get_node_or_null("Player")

func interact():
	if not player_ref: return
	
	# Если игрок в розыске, полиция может его арестовать или взять взятку
	if player_ref.wanted > 0:
		print("Полиция: Ты в розыске. Давай ", BRIBE_PRICE, " Р, и мы забудем.")
		if player_ref.money >= BRIBE_PRICE:
			player_ref.money -= BRIBE_PRICE
			player_ref.wanted = 0
			print("Ты дал взятку. Розыск сброшен.")
		else:
			print("Не хватает денег на взятку. Тебя арестовывают!")
			player_ref.go_to_jail()
	else:
		print("Полиция: Ты чист перед законом. Иди своей дорогой.")
