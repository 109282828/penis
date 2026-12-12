extends StaticBody3D

var player_ref = null

func _ready():
	player_ref = get_parent().get_parent().get_node_or_null("Player")

func interact():
	if not player_ref: return
	if player_ref.money >= 2000:
		player_ref.money -= 2000
		player_ref.wanted = 0 # Сброс розыска (типа "договорился")
		print("Ты потратил 2000 Р в баре. Розыск сброшен, все тебя уважают!")
	else:
		print("Не хватает денег на бар (нужно 2000 Р)!")
