extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var hunger = 100.0
var food = 0
var money = 1000
var wanted = 0
var in_jail = false
var on_bike = false
var current_bike = null
var current_slot = 0

# БИЗНЕС
var has_business = false
var business_timer = 0.0
var business_income = 50.0

# КВАРТИРА
var has_apartment = false
var in_apartment = false

func _ready():
	camera = $Camera3D
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta):
	if not in_jail and not in_apartment:
		# Ходьба / Езда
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
		
		# Голод
		hunger -= 0.5 * delta
		if hunger <= 0:
			hunger = 0
			health -= 1.0 * delta
	
	# ПАССИВНЫЙ ДОХОД
	if has_business:
		business_timer += delta
		if business_timer >= 10.0:
			money += business_income
			business_timer = 0.0

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		interact()
	if event is InputEventKey and event.pressed and event.keycode == KEY_B:
		if in_apartment:
			exit_apartment()

func interact():
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 3.0)
	query.exclude = [self.get_rid()]
	var result = space_state.intersect_ray(query)
	
	if result:
		var target = result.collider
		if target.name == "RentDoor":
			rent_apartment()
		elif target.name == "Bed" and in_apartment:
			sleep_in_bed()

func rent_apartment():
	if has_apartment:
		print("У тебя уже есть квартира!")
		return
		
	if money >= 2000:
		money -= 2000
		has_apartment = true
		print("Ты снял квартиру за 2000 Р! Теперь можно спать и восстанавливать силы.")
		# Заходим внутрь
		in_apartment = true
		global_position = Vector3(0, 100, 0) # Телепорт в интерьер
	else:
		print("Не хватает денег на аренду! Нужно 2000 Р.")

func exit_apartment():
	in_apartment = false
	global_position = Vector3(100, 2, 0) # Возврат ко входу

func sleep_in_bed():
	if in_apartment and has_apartment:
		health = 100
		hunger = 100
		print("Ты поспал в кровати. Здоровье и голод восстановлены!")
