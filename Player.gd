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
	
	if has_business:
		business_timer += delta
		if business_timer >= 10.0:
			money += 100 + (reputation * 10)
			business_timer = 0.0

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		if in_car:
			exit_car()
		else:
			interact()
	if event is InputEventKey and event.pressed and event.keycode == KEY_F:
		eat_food()
	if event is InputEventKey and event.pressed and event.keycode == KEY_T:
		call_police()
	if event is InputEventKey and event.pressed and event.keycode == KEY_B:
		pay_bribe()
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		save_game()

func interact():
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 3.0)
	query.exclude = [self.get_rid()]
	var result = space_state.intersect_ray(query)
	
	if result:
		var target = result.collider
		if target.name == "Mom":
			talk_to_mom()
		elif target.has_method("take_damage"):
			target.take_damage(20)
			wanted = 2
			await get_tree().create_timer(5.0).timeout
			if wanted > 0:
				go_to_jail()
		elif target.name == "Car":
			enter_car(target)
		elif target.name == "Shop":
			buy_food()
		elif target.name == "School":
			go_to_school()
		elif target.name == "Business":
			open_business()
		elif target.name == "ClothesShop":
			buy_clothes()
		elif target.name == "CarShop":
			buy_car()

func talk_to_mom():
	if grade < 3:
		print("Мама: Ты опять двоечник! Получай!")
		health -= 20
		print("Мама тебя ударила. Здоровье: ", health)
	else:
		print("Мама: Молодец, сынок! Вот тебе на карманные.")
		money += 200

func save_game():
	var save_dict = {
		"money": money,
		"health": health,
		"hunger": hunger,
		"food": food,
		"grade": grade,
		"reputation": reputation,
		"has_business": has_business
	}
	var file = FileAccess.open("user://savegame.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(save_dict))
	file.close()
	print("Прогресс сохранен!")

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
			has_business = data.get("has_business", false)
			print("Прогресс загружен!")
