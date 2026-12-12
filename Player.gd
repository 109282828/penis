extends CharacterBody3D

const SPEED = 5.0
const BIKE_SPEED = 15.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var hunger = 100.0
var money = 1000
var wanted = 0
var on_bike = false
var current_bike = null
var current_slot = 0

# РАБОТА
var current_job = "Безработный"
var job_salary = 0
var is_working = false
var work_location = Vector3.ZERO
var work_timer = 0.0
var delivery_points = []
var delivery_index = 0

func _ready():
	camera = $Camera3D
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	var inv_ui = CanvasLayer.new()
	inv_ui.set_script(load("res://InventoryUI.gd"))
	add_child(inv_ui)
	var phone = Node3D.new()
	phone.set_script(load("res://Phone.gd"))
	phone.name = "Phone"
	add_child(phone)

func _physics_process(delta):
	# Ходьба/Езда
	if not on_bike:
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
	else:
		var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
		var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			velocity.x = direction.x * BIKE_SPEED
			velocity.z = direction.z * BIKE_SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, BIKE_SPEED)
			velocity.z = move_toward(velocity.z, 0, BIKE_SPEED)
		move_and_slide()
		if current_bike:
			current_bike.global_position = global_position + Vector3(0, -0.5, 0)

	# ЛОГИКА РАБОТЫ
	if is_working:
		work_timer += delta
		
		# Курьер: нужно ездить по точкам
		if current_job == "Курьер":
			if delivery_index < delivery_points.size():
				if global_position.distance_to(delivery_points[delivery_index]) < 8.0:
					print("Ты доставил заказ в точку ", delivery_index + 1)
					money += 100
					delivery_index += 1
					if delivery_index >= delivery_points.size():
						print("Смена курьера окончена! Ты заработал 300 Р.")
						is_working = false
						current_job = "Безработный"
			else:
				is_working = false

		# Программист/Официант: нужно стоять на месте и работать
		elif current_job in ["Программист", "Официант"]:
			if global_position.distance_to(work_location) < 5.0:
				# Каждую минуту капает бабло
				if work_timer >= 60.0:
					var earned = int(job_salary / 60)
					money += earned
					print("Ты поработал минуту. +", earned, " Р")
					work_timer = 0.0
			else:
				print("Ты отошел от рабочего места! Вернись.")

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		interact()

func start_job_minigame():
	if current_job == "Курьер":
		delivery_points.clear()
		for i in range(3):
			delivery_points.append(Vector3(randf_range(-300, 300), 0, randf_range(-300, 300)))
		delivery_index = 0
		is_working = true
		print("Ты устроился курьером! Езжай по точкам на велике.")
	elif current_job == "Программист":
		work_location = Vector3(randf_range(-300, 300), 0, randf_range(-300, 300))
		print("Ты устроился программистом! Приезжай в офис по GPS и исправляй ошибки.")
		is_working = false # Работа начнется, когда приедет
	elif current_job == "Официант":
		work_location = Vector3(randf_range(-300, 300), 0, randf_range(-300, 300))
		print("Ты устроился официантом! Приезжай в кафе по GPS и носи еду.")
		is_working = false

func interact():
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 3.0)
	query.exclude = [self.get_rid()]
	var result = space_state.intersect_ray(query)
	
	if result:
		var target = result.collider
		if target.name == "Bike":
			if not on_bike:
				on_bike = true
				current_bike = target
			else:
				on_bike = false
				current_bike = null
		# ВХОД НА РАБОТУ (F на здании)
		elif target.name == "WorkBuilding":
			if current_job in ["Программист", "Официант"] and global_position.distance_to(work_location) < 10.0:
				is_working = true
				print("Ты зашел в здание. Начал работать!")
				if current_job == "Программист":
					print("Ты исправляешь баги в коде...")
				elif current_job == "Официант":
					print("Ты носишь подносы с едой...")
