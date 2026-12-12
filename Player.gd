extends CharacterBody3D

const SPEED = 5.0
const BIKE_SPEED = 15.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var money = 1000
var wanted = 0
var in_jail = false
var on_bike = false
var current_bike = null
var current_slot = 0

# РАБОТА
var current_job = "Безработный"
var is_working = false

# ВЗЛОМ
var in_apartment = false
var loot_bag = [] # Рюкзак с вещами
var is_hacking = false

func _ready():
	camera = $Camera3D
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	# Добавляем UI взлома
	var lock_ui = CanvasLayer.new()
	lock_ui.set_script(load("res://Lockpick.gd"))
	lock_ui.name = "LockpickUI"
	add_child(lock_ui)

func _physics_process(delta):
	if not on_bike and not in_apartment:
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
	elif in_apartment:
		# Движение внутри квартиры (та же логика, но без гравитации если надо)
		if not is_on_floor():
			velocity.y -= 9.8 * delta
		var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
		var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)
		move_and_slide()

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		interact()
	# Закрыть квартиру и выйти
	if event is InputEventKey and event.pressed and event.keycode == KEY_B and in_apartment:
		exit_apartment()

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
			get_node("LockpickUI").start_pick() # Запускаем мини-игру
		elif target.name == "Loot" and in_apartment:
			loot_bag.append(target.get_meta("item_name", "Хлам"))
			print("Ты взял: ", target.get_meta("item_name", "Хлам"))
			target.queue_free() # Удаляем предмет с карты

func enter_apartment():
	is_hacking = false
	in_apartment = true
	print("Ты внутри квартиры. Собирай вещи (F) и выходи (B).")
	# Телепортируем камеру в "интерьер квартиры"
	global_position = Vector3(0, 100, 0) # Условная точка интерьера
	# В реальности здесь нужно загрузить другую сцену, но пока так

func fail_lockpick():
	is_hacking = false
	wanted += 1
	print("Тебя заметили! Розыск +1.")

func exit_apartment():
	in_apartment = false
	print("Ты вышел из квартиры. В рюкзаке: ", loot_bag)
	# Возвращаемся обратно
	global_position = Vector3(-50, 2, -50)
	# Тут можно сохранить лут в деньги (если в ломбарде)
