extends StaticBody3D

var player_ref = null
var rep_system = null

func _ready():
	player_ref = get_parent().get_parent().get_node_or_null("Player")
	# Ищем систему репутации у игрока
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
	
	if rep_system.reputation_level == 0:
		if player_ref.money >= 500:
			player_ref.money -= 500
			rep_system.buy_outfit(1)
			print("Ты купил обычную одежду за 500 Р.")
		else:
			print("Не хватает денег на обычную одежду (500 Р).")
			
	elif rep_system.reputation_level == 1:
		if player_ref.money >= 2000:
			player_ref.money -= 2000
			rep_system.buy_outfit(2)
			print("Ты купил стильный костюм за 2000 Р.")
		else:
			print("Не хватает денег на стильный костюм (2000 Р).")
			
	elif rep_system.reputation_level == 2:
		if player_ref.money >= 10000:
			player_ref.money -= 10000
			rep_system.buy_outfit(3)
			print("Ты купил элитный костюм за 10000 Р.")
		else:
			print("Не хватает денег на элитный костюм (10000 Р).")
	else:
		print("У тебя уже самая лучшая одежда!")
