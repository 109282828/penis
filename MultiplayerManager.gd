extends Node

var peer = ENetMultiplayerPeer.new()
var is_host = false
var player_scene = preload("res://Player.tscn")

func host_game(port: int):
	var error = peer.create_server(port, 4) # До 4 игроков
	if error != OK:
		print("Ошибка создания сервера: ", error)
		return
	multiplayer.multiplayer_peer = peer
	is_host = true
	print("Сервер создан на порту: ", port)
	
	# Спавним хоста (себя)
	spawn_player(multiplayer.get_unique_id())

func join_game(ip: String, port: int):
	var error = peer.create_client(ip, port)
	if error != OK:
		print("Ошибка подключения: ", error)
		return
	multiplayer.multiplayer_peer = peer
	print("Подключение к ", ip, ":", port)

func spawn_player(id: int):
	var player = player_scene.instantiate()
	player.name = str(id)
	player.set_multiplayer_authority(id)
	
	# Если это мы, добавляем камеру и управление
	if id == multiplayer.get_unique_id():
		player.get_node("Camera3D").current = true
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	else:
		player.get_node("Camera3D").queue_free() # Убираем камеру у других
	
	# Добавляем в мир
	get_tree().current_scene.add_child(player)

# Коллбеки сети
func _on_peer_connected(id: int):
	print("Игрок подключился: ", id)
	if is_host:
		spawn_player(id)

func _on_peer_disconnected(id: int):
	print("Игрок отключился: ", id)
	var player = get_tree().current_scene.get_node_or_null(str(id))
	if player:
		player.queue_free()

func _ready():
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
