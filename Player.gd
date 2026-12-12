extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var money = 1000
var wanted = 0
var grade = 5
var is_seated = false

# РАБОТА
var current_job = "Безработный"
var job_salary = 0
var work_timer = 0.0
var is_working = false

# БИЗНЕС
var has_business = false
var business_timer = 0.0
var business_income = 100.0 # 100 рублей каждые 10 секунд

func _ready():
	camera = $Camera3D
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	load_game()
	
	# Создаем телефон
	var phone = Node3D.new()
	phone.set_script(load("res://Phone.gd"))
	phone.name = "Phone"
	add_child(phone)

func _physics_process(delta):
	if not is_seated and not in_jail:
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
	
	# ЗАРПЛАТА КАЖДЫЙ ЧАС
	if current_job != "Безработный" and is_working:
		work_timer += delta
		if work_timer >= 3600.0: # 1 час реального времени
			money += job_salary
			work_timer = 0.0
			print("Ты получил зарплату: +", job_salary, " Р")

	# ПАССИВНЫЙ ДОХОД
	if has_business:
		business_timer += delta
		if business_timer >= 10.0:
			money += business_income
			business_timer = 0.0
			print("Бизнес принес прибыль: +", business_income, " Р")

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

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
		if target.name == "WorkBuilding":
			is_working = true
			print("Ты на рабочем месте. ЗП капает.")
		elif target.name == "BusinessBuilding":
			buy_business()

func buy_business():
	if has_business:
		print("У тебя уже есть бизнес!")
		return
		
	if money >= 10000:
		money -= 10000
		has_business = true
		print("Ты купил бизнес за 10000 Р! Теперь он приносит 100 Р каждые 10 сек.")
	else:
		print("Не хватает денег на бизнес! Нужно 10000 Р.")
