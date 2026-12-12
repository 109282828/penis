extends CharacterBody3D

const SPEED = 5.0
const BIKE_SPEED = 15.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var hunger = 100.0
var food = 0
var money = 1000
var wanted = 0
var in_jail = false
var grade = 5
var reputation = 0

var on_bike = false
var current_bike = null
var in_school_building = false
var in_classroom = false
var is_seated = false

var current_slot = 0
var is_smoking = false
var smoke_timer = 0.0

# РАБОТА
var current_job = "Безработный"
var job_salary = 0
var work_timer = 0.0

func _ready():
	camera = $Camera3D
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	# Создаем UI инвентаря
	var inv_ui = CanvasLayer.new()
	inv_ui.set_script(load("res://InventoryUI.gd"))
	add_child(inv_ui)
	
	# Создаем телефон (вешаем на игрока)
	var phone = Node3D.new()
	phone.set_script(load("res://Phone.gd"))
	phone.name = "Phone"
	add_child(phone)

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)
		
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not in_jail:
			use_item()

func _physics_process(delta):
	# Ходьба и езда (код из прошлого сообщения)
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
			current_bike.rotation.y = rotation.y
	
	# ЗАРПЛАТА КАЖДЫЙ ЧАС
	if current_job != "Безработный":
		work_timer += delta
		if work_timer >= 3600.0: # 1 час реального времени
			money += job_salary
			work_timer = 0.0
			print("Зарплата: +", job_salary, " Р")

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		interact()
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_1: current_slot = 0
		elif event.keycode == KEY_2: current_slot = 1
		elif event.keycode == KEY_3: current_slot = 2
		elif event.keycode == KEY_4: current_slot = 3
		elif event.keycode == KEY_5: current_slot = 4

func use_item():
	if current_slot == 0:
		punch()
	elif current_slot == 1:
		smoke_cigarette()

func punch():
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 2.0)
	var result = space_state.intersect_ray(query)
	if result:
		var target = result.collider
		if target.has_method("take_damage"):
			target.take_damage(10)

func smoke_cigarette():
	if not is_smoking:
		is_smoking = true
		smoke_timer = 60.0
		print("Ты куришь.")
	else:
		print("Ты уже куришь.")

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
		elif target.name == "SchoolDoor":
			get_tree().change_scene_to_file("res://SchoolInterior.tscn")
		elif target.name == "ApartmentDoor":
			rob_apartment()
		elif target.name == "LombardDoor":
			sell_loot()

func rob_apartment():
	print("Ты взламываешь дверь...")
	await get_tree().create_timer(3.0).timeout
	money += 500
	wanted += 3
	print("Ты украл вещи и продал их. +500 Р")

func sell_loot():
	print("Ты сдал вещи в ломбард.")
