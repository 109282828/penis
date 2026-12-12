extends Node

var save_path = "user://savegame.json"

func save_game(player):
	var data = {
		"money": player.money,
		"health": player.health,
		"hunger": player.hunger,
		"wanted": player.wanted
	}
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	print("Игра сохранена!")

func load_game(player):
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		var data = JSON.parse_string(file.get_as_text())
		file.close()
		if data:
			player.money = data.get("money", 500)
			player.health = data.get("health", 100)
			player.hunger = data.get("hunger", 100)
			player.wanted = data.get("wanted", 0)
			print("Игра загружена!")
