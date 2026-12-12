extends Node

var reputation_level = 0 # 0 - бомж, 1 - обычный, 2 - стильный, 3 - элита
var outfit_name = "Рванье"

func buy_outfit(level):
	if level > reputation_level:
		reputation_level = level
		match level:
			1: outfit_name = "Обычная одежда"
			2: outfit_name = "Стильный костюм"
			3: outfit_name = "Элитный костюм"
		print("Ты купил одежду: ", outfit_name)
