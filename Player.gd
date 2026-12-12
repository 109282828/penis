extends CharacterBody3D

const SPEED = 5.0
const BIKE_SPEED = 15.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var hunger = 100.0
var food = 0
var money = 1000 # Стартовые деньги
var wanted = 0
var in_jail = false
var grade = 5
var reputation = 0

var on_bike = false
var current_bike = null
var in_school_building = false
var in_classroom = false
var is_seated = false

func _ready():
	camera = $Camera3D
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

func _physics_process(delta):
	if not on_bike:
		# Обычная ходьба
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
		if not is_on_floor():
			velocity.y -= 9.8 * delta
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

func _unhandled_input(event):
	if event.is_action_pressed("interact"): # Кнопка F
		interact()
	if event is InputEventKey and event.pressed and event.keycode == KEY_E:
		make_paper_plane()

func interact():
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 3.0)
	query.exclude = [self.get_rid()]
	var result = space_state.intersect_ray(query)
	
	if result:
		var target = result.collider
		if target.name == "Bike":
			ride_bike(target)
		elif target.name == "SchoolDoor":
			enter_school()
		elif target.name == "ApartmentDoor":
			rob_apartment()
		elif target.name == "Desk" and in_classroom:
			sit_at_desk()
		elif target.name == "LombardDoor":
			sell_loot()

func ride_bike(bike):
	if not on_bike:
		on_bike = true
		current_bike = bike
		print("Ты сел на велик. WASD - ехать, F - слезть.")
	else:
		on_bike = false
		current_bike = null
		print("Ты слез с велика.")

func enter_school():
	if not in_school_building:
		in_school_building = true
		print("Ты зашел в школу. Найди класс.")
		# Телепорт внутрь (в реальности тут загрузка сцены)
		global_position = Vector3(150, 2, -90)
	else:
		in_school_building = false
		print("Ты вышел из школы.")
		global_position = Vector3(150, 2, -95)

func sit_at_desk():
	if in_classroom and not is_seated:
		is_seated = true
		print("Ты сел за парту. Жди звонка.")

func make_paper_plane():
	if in_classroom and not is_seated:
		print("Ты пустил бумажный самолетик!")
		# Тут логика полета самолетика
		wanted += 1
		if wanted > 0:
			print("Учитель заметил! Тебя наказали.")
	else:
		print("Ты не в классе.")

func rob_apartment():
	print("Ты пытаешься взломать дверь...")
	# Логика взлома (мини-игра или таймер)
	await get_tree().create_timer(3.0).timeout
	print("Дверь открыта! Ты заходишь внутрь.")
	# Внутри квартиры
	money += 500
	print("Ты украл вещи и продал их в ломбард. +500 Р")
	wanted += 3
	if wanted > 0:
		print("Полиция в пути!")

func sell_loot():
	print("Ты сдал вещи в ломбард.")
	# Логика продажи
