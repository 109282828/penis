extends StaticBody3D

var player_ref = null
const HEAL_PRICE = 1000 # Средняя цена за лечение по РФ (в игре)

func _ready():
	player_ref = get_parent().get_parent().get_node_or_null("Player")

func interact():
	if not player_ref: return
	
	if player_ref.health >= 100:
		print("Ты здоров, лечение не требуется.")
		return
		
	if player_ref.money >= HEAL_PRICE:
		player_ref.money -= HEAL_PRICE
		player_ref.health = 100
		print("Ты вылечился в больнице за ", HEAL_PRICE, " Р. Здоровье: 100")
	else:
		print("Не хватает денег на лечение (нужно ", HEAL_PRICE, " Р)!")
