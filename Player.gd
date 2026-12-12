extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var hunger = 100.0
var food = 0
var money = 500
var wanted = 0
var in_jail = false
var grade = 5
var reputation = 0

var in_car = false
var current_car = null
var has_business = false
var business_timer = 0.0
var has_apartment = false

var has_weapon = false
var has_gun = false

# РАБОТА
var current_job = "Безработный"
var job_salary = 0
var work_timer = 0.0

# ШКОЛА
var in_school = false
var school_timer = 0.0
var lesson_active = false

func _ready():
	camera = $Camera3D
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	load_game()

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

func _physics_process(delta):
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
		
		hunger -= 0.5 * delta
		if hunger <= 0:
			hunger = 0
			health -= 1.0 * delta
		
		if health < 100 and hunger > 20:
			health += 0.1 * delta
			if health > 100: health = 100
	
	# ЕСЛИ ЕСТЬ РАБОТА (ЗП каждый час)
	if current_job != "Безработный":
		work_timer += delta
		if work_timer >= 3600.0: # 3600 секунд = 1 час реального времени
			money += job_salary
			work_timer = 0.0
			print("Ты получил зарплату: +", job_salary, " Р")
	
	# ШКОЛА (10 минут на урок)
	if in_school and lesson_active:
		school_timer -= delta
		if school_timer <= 0:
			lesson_active = false
			in_school = false
			print("Урок закончился! Ты вышел из школы.")
			# Возвращаем игрока на улицу
			global_position = Vector3(15, 2, -30)

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		if in_car:
			exit_car()
		else:
			interact()
	if event is InputEventKey and event.pressed and event.keycode == KEY_F:
		eat_food()
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		save_game()

func interact():
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 3.0)
	query.exclude = [self.get_rid()]
	var result = space_state.intersect_ray(query)
	
	if result:
		var target = result.collider
		if target.name == "School":
			go_to_school()
		elif target.name == "Car":
			enter_car(target)
		# Добавь остальные объекты...

func go_to_school():
	if in_school: return
	in_school = true
	lesson_active = true
	school_timer = 600.0 # 10 минут (600 секунд)
	print("=== УРОК НАЧАЛСЯ ===")
	print("Вопрос: 2 + 2 * 2 = ?")
	print("1. 6")
	print("2. 8")
	print("3. 4")
	
	# Ждем ввода от игрока
	await get_tree().create_timer(5.0).timeout # Даем 5 секунд на ответ (для теста)
	
	# Если игрок нажал правильный вариант (в коде это проверка на ввод)
	# Тут мы просто дадим правильный ответ для теста
	print("Ты ответил правильно! Оценка повышена.")
	grade += 1

func enter_car(car):
	in_car = true
	current_car = car
	car.is_occupied = true
	camera.reparent(car)
	camera.position = Vector3(0, 1.5, 0)

func exit_car():
	in_car = false
	if current_car:
		current_car.is_occupied = false
		camera.reparent(self)
		camera.position = Vector3(0, 0.5, 0)
		global_position = current_car.global_position + Vector3(2, 0, 0)
		current_car = null

func save_game():
	var save_dict = {
		"money": money, "health": health, "hunger": hunger, "food": food,
		"grade": grade, "reputation": reputation, "current_job": current_job
	}
	var file = FileAccess.open("user://savegame.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(save_dict))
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
			food = data.get("food", 0)
			grade = data.get("grade", 5)
			reputation = data.get("reputation", 0)
			current_job = data.get("current_job", "Безработный")
