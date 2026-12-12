extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var hunger = 100.0
var money = 500
var wanted = 0

var in_car = false
var current_car = null
var in_toilet = false
var is_smoking = false
var smoke_timer = 0.0
var is_hidden = false
var is_dead = false
var job_system: Node

func _ready():
	camera = $Camera3D
	
	# Полоски здоровья и голода
	var stats_ui = CanvasLayer.new()
	stats_ui.set_script(load("res://StatsUI.gd"))
	add_child(stats_ui)
	
	# Затемнение экрана
	var fade = CanvasLayer.new()
	fade.set_script(load("res://FadeScreen.gd"))
	add_child(fade)
	
	# Система работы
	job_system = Node.new()
	job_system.set_script(load("res://JobSystem.gd"))
	add_child(job_system)
	
	load_game()

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()
		get_tree().quit()

func _physics_process(delta):
	if is_dead: return
	
	if not in_car:
		if not is_on_floor():
			velocity.y -= 9.8 * delta
		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
			velocity.y = JUMP_VELOCITY
		var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
		var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)
		move_and_slide()
		
	# ГОЛОД (уменьшается со временем)
	hunger -= 0.5 * delta
	if hunger <= 0:
		hunger = 0
		health -= 1.0 * delta
		if health <= 0 and not is_dead:
			die()
		
	# КУРЕНИЕ
	if is_smoking:
		smoke_timer -= delta
		if smoke_timer <= 0:
			is_smoking = false
			if in_toilet and not is_hidden:
				caught_by_principal()

func _input(event):
	if event is InputEventMouseMotion and not in_car and not is_dead:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		interact()
	if event is InputEventKey and event.pressed and event.keycode == KEY_C:
		start_smoking()

func start_smoking():
	if not is_smoking and not is_dead:
		is_smoking = true
		smoke_timer = 10.0
		print("Ты закурил...")

func interact():
	if is_dead: return
	
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 3.0)
	query.exclude = [self.get_rid()]
	var result = space_state.intersect_ray(query)
	
	if result:
		var target = result.collider
		
		# МАШИНА
		if target.name.to_lower().contains("car") and not in_car:
			enter_car(target)
			
		# ДВЕРЬ ТУАЛЕТА
		elif target.name == "ToiletDoor":
			in_toilet = not in_toilet
			print("Ты зашел в туалет." if in_toilet else "Ты вышел из туалета.")
			
		# КАБИНКА В ТУАЛЕТЕ
		elif target.name == "ToiletCabin":
			is_hidden = not is_hidden
			print("Ты спрятался за кабинкой." if is_hidden else "Ты вышел из-за кабинки.")
			
		# МАГАЗИН (ПОКУПКА ЕДЫ)
		elif target.name == "Shop":
			if money >= 100:
				money -= 100
				hunger = min(100.0, hunger + 30.0)
				print("Ты купил еду за 100 Р. Голод восстановлен до ", int(hunger))
			else:
				print("Не хватает денег на еду!")
				
		# ЗДАНИЕ РАБОТЫ
		elif target.name.to_lower().contains("job"):
			job_system.start_job("Курьер", 500)

func enter_car(car):
	in_car = true
	current_car = car
	car.is_occupied = true
	camera.reparent(car)
	camera.position = Vector3(0, 1.5, 0)
	print("Ты угнал машину!")

func die():
	is_dead = true
	print("Ты умер!")
	await get_tree().create_timer(2.0).timeout
	health = 100
	hunger = 100
	is_dead = false
	global_position = Vector3(0, 2, 50)
	print("Ты очнулся дома.")

func caught_by_principal():
	print("Директор поймал тебя за курением в туалете!")
	await get_tree().create_timer(2.0).timeout
	health -= 30
	in_toilet = false
	is_hidden = false
	global_position = Vector3(0, 2, 50)
	print("Мама отпиздила тебя ремнем. Здоровье: ", health)

func save_game():
	var save_data = {
		"money": money,
		"health": health,
		"hunger": hunger,
		"wanted": wanted
	}
	var file = FileAccess.open("user://savegame.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(save_data))
	file.close()

func load_game():
	if FileAccess.file_exists("user://savegame.json"):
		var file = FileAccess.open("user://savegame.json", FileAccess.READ)
		var data = JSON.parse_string(file.get_as_text())
		file.close()
		if data:
			money = data.get("money", 500)
			health = data.get("health", 100)
			hunger = data.get("hunger", 100)
			wanted = data.get("wanted", 0)
