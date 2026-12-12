extends Node

var socket: WebSocketPeer = WebSocketPeer.new()
var room_code = ""
var is_host = false
var my_id = ""
# Твоя ссылка с Render (wss:// для WebSocket)
var server_url = "wss://penis-server.onrender.com/socket.io/?EIO=4&transport=websocket"

func host_game():
	socket.connect_to_url(server_url)
	is_host = true
	print("Подключение к серверу (Хост)...")

func join_game(code: String):
	room_code = code
	socket.connect_to_url(server_url)
	is_host = false
	print("Подключение к комнате: ", code)

func _process(delta):
	socket.poll()
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		while (socket.get_available_packet_count() > 0):
			var packet = socket.get_packet().get_string_from_utf8()
			handle_packet(packet)

func handle_packet(msg: String):
	if msg.begins_with("0"): # Handshake
		socket.send_text("40")
		if is_host: 
			socket.send_text('42["create_room"]')
		else: 
			socket.send_text('42["join_room",{"code":"' + room_code + '"}]')
	elif msg.begins_with("42"):
		var data_str = msg.substr(2)
		var data = JSON.parse_string(data_str)
		if data == null: return
		
		if data[0] == "room_created":
			room_code = data[1].code
			print("КОД КОМНАТЫ: ", room_code)
			get_parent().show_room_code(room_code)
		elif data[0] == "room_joined":
			if data[1].success:
				print("Ты подключился!")
				get_parent().start_game()
		elif data[0] == "player_moved":
			var other = get_parent().get_node_or_null(data[1].id)
			if other:
				other.global_position = Vector3(data[1].x, data[1].y, data[1].z)

func send_move(pos: Vector3):
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.send_text('42["move",{"room":"' + room_code + '","x":' + str(pos.x) + ',"y":' + str(pos.y) + ',"z":' + str(pos.z) + '}]')
