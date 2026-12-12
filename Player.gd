extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var money = 1000
var wanted = 0
var in_jail = false
var on_bike = false
var current_bike = null

# БИЗНЕС И ДОХОД
var has_business = false
var business_timer = 0.0
var business_income = 50.0 # 50 рублей каждые 10 секунд

# ДОМ
var in_house = false

func _ready():
	camera = $Camera3D
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta):
	if not in_jail and not in_house:
		# Ходьба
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
	
	# ПАССИВНЫЙ ДОХОД (если куплен бизнес)
	if has_business:
		business_timer += delta
		if business_timer >= 10.0: # Каждые 10 секунд
			money += business_income
			business_timer = 0.0
			print("Бизнес принес прибыль: +", business_income, " Р")

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		interact()
	if event is InputEventKey and event.pressed and event.keycode == KEY_B and in_house:
		exit_house()

func interact():
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 3.0)
	query.exclude = [self.get_rid()]
	var result = space_state.intersect_ray(query)
	
	if result:
		var target = result.collider
		if target.name == "HomeDoor":
			enter_house()
		elif target.name == "BusinessBuilding":
			buy_business()

func buy_business():
	if has_business:
		print("У тебя уже есть бизнес!")
		return
		
	if money >= 10000:
		money -= 10000
		has_business = true
		print("Ты купил бизнес за 10000 Р! Теперь он приносит пассивный доход.")
	else:
		print("Не хватает денег на бизнес! Нужно 10000 Р.")

func enter_house():
	in_house = true
	print("Ты зашел в дом. Нажми B чтобы выйти.")
	global_position = Vector3(0, 100, 0) # Телепорт в интерьер

func exit_house():
	in_house = false
	global_position = Vector3(0, 2, 5) # Возврат ко входу
