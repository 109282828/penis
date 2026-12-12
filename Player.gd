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

# РАБОТА И GPS
var current_job = "Безработный"
var job_salary = 0
var work_timer = 0.0
var is_at_work = false
var gps_node: Node3D
var work_location = Vector3(200, 0, 200) # Координаты офиса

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
	
	# Создаем GPS маркер
	gps_node = Node3D.new()
	gps_node.set_script(load("res://GPS.gd"))
	gps_node.name = "GPSMarker"
	add_child(gps_node)

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not in_jail:
			use_item()

func _physics_process(delta):
	# Ходьба (код пропущен для краткости, оставь как было)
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
		# Езда на велике
		pass
	
	# ПРОВЕРКА НА РАБОТЕ
	if current_job != "Безработный":
		# Если мы близко к месту работы (в радиусе 5 метров)
		if global_position.distance_to(work_location) < 5.0:
			is_at_work = true
			work_timer += delta
			if work_timer >= 60.0: # Каждую минуту на работе
				money += int(job_salary / 60) # Начисляем за минуту
				work_timer = 0.0
				print("Ты поработал минуту. +", int(job_salary / 60), " Р")
		else:
			is_at_work = false

func set_job_marker():
	work_location = Vector3(randf_range(-500, 500), 0, randf_range(-500, 500))
	gps_node.set_target(work_location)
	print("GPS: Маркер работы установлен!")

func buy_food():
	if money >= 100:
		money -= 100
		food += 1
		print("Ты купил еду. Осталось: ", money, " Р")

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

func interact():
	# (Код взаимодействия с дверями и великом)
	pass
