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
var in_jail = false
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

# ВЗЛОМ
var is_hacking = false
var hack_progress = 0.0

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

	# ЛОГИКА ВЗЛОМА
	if is_hacking:
		hack_progress += delta
		print("Взлом: ", int(hack_progress), "%")
		if hack_progress >= 3.0: # 3 секунды на взлом
			is_hacking = false
			money += 500
			wanted += 1
			print("Ты взломал квартиру! Украл вещи на 500 Р. Тебя ищет полиция!")
			if wanted >= 3:
				arrest_player()

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		interact()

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
		elif target.name == "ApartmentDoor" and not is_hacking:
			is_hacking = true
			print("Ты начал взлом двери. Жди 3 секунды...")

func arrest_player():
	in_jail = true
	wanted = 0
	print("=== ТЕБЯ АРЕСТОВАЛИ ===")
	print("Ты в полицейском участке. Жди маму (2 минуты)...")
	# Через 2 минуты мама забирает
	await get_tree().create_timer(120.0).timeout
	in_jail = false
	print("Мама забрала тебя из участка. Она зла.")
	health -= 20
	print("Дома мама тебя отпиздила. Здоровье: ", health)
