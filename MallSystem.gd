extends StaticBody3D

var player_ref = null
var rep_system = null

func _ready():
	player_ref = get_parent().get_parent().get_node_or_null("Player")
	if player_ref:
		rep_system = player_ref.get_node_or_null("Reputation")
		if not rep_system:
			rep_system = Node.new()
			rep_system.set_script(load("res://Reputation.gd"))
			rep_system.name = "Reputation"
			player_ref.add_child(rep_system)

func interact():
	if not player_ref or not rep_system: return
	
	print("=== ТЫ В ТОРГОВОМ ЦЕНТРЕ ===")
	print("Твоя текущая одежда: ", rep_system.outfit_name)
	
	# Покупка еды
	if player_ref.money >= 300 and player_ref.hunger < 100:
		player_ref.money -= 300
		player_ref.hunger = min(100.0, player_ref.hunger + 30.0)
		print("Ты купил еду за 300 Р. Голод: ", int(player_ref.hunger))
		
	# Покупка одежды (повышение репутации)
	if rep_system.reputation_level == 0 and player_ref.money >= 500:
		player_ref.money -= 500
		rep_system.buy_outfit(1)
	elif rep_system.reputation_level == 1 and player_ref.money >= 2000:
		player_ref.money -= 2000
		rep_system.buy_outfit(2)
	elif rep_system.reputation_level == 2 and player_ref.money >= 10000:
		player_ref.money -= 10000
		rep_system.buy_outfit(3)
	else:
		print("Одежда куплена или не хватает денег.")
