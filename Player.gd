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

# ИНВЕНТАРЬ
var current_slot = 0
var is_smoking = false
var smoke_timer = 0.0

func _ready():
	camera = $Camera3D
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	# Создаем UI инвентаря
	var inv_ui = CanvasLayer.new()
	inv_ui.set_script(load("res://InventoryUI.gd"))
	add_child(inv_ui)

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)
		
	# Стрельба или удар (ЛКМ)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not in_jail:
			use_item()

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
		# Езда на велике
		pass # Оставим как было

	# Логика курения
	if is_smoking:
		smoke_timer -= delta
		if smoke_timer <= 0:
			is_smoking = false
			print("Сигарета потухла.")

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		interact()
		
	# Получаем нажатие кнопок 1-5 для смены слота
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
	print("Ты ударил кулаком.")
	# Тут проверка на удар по NPC или двери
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
		smoke_timer = 60.0 # Курится 1 минуту
		print("Ты достал сигарету и начал курить (1 минута).")
		# Можно добавить эффект дыма на экране
	else:
		print("Ты уже куришь.")

func interact():
	# Логика взаимодействия с дверями (F)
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
				print("Сел на велик.")
			else:
				on_bike = false
				current_bike = null
				print("Слез с велика.")
		elif target.name == "SchoolDoor":
			get_tree().change_scene_to_file("res://SchoolInterior.tscn")
