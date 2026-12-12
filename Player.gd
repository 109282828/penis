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

func _ready():
	camera = $Camera3D
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	load_game()

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)
		
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if has_gun and not in_car and not in_jail:
			shoot()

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
	if event is InputEventKey and event.pressed and event.keycode == KEY_X:
		call_taxi()

func shoot():
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 50.0)
	query.exclude = [self.get_rid()]
	var result = space_state.intersect_ray(query)
	
	if result:
		var target = result.collider
		if target.has_method("take_damage"):
			target.take_damage(100)
			wanted = 5 # Максимальный розыск (вертолет)
			await get_tree().create_timer(5.0).timeout
			if wanted > 0:
				go_to_jail()

func interact():
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 3.0)
	query.exclude = [self.get_rid()]
	var result = space_state.intersect_ray(query)
	
	if result:
		var target = result.collider
		if target.name == "Mom":
			talk_to_mom()
		elif target.name == "Shop" and has_weapon:
			rob_shop()
		elif target.name == "Shop":
			buy_food()
		elif target.has_method("take_damage"):
			target.take_damage(20)
			wanted = 2
			await get_tree().create_timer(5.0).timeout
			if wanted > 0:
				go_to_jail()
		elif target.name == "Car":
			enter_car(target)
		elif target.name == "School":
			go_to_school()
		elif target.name == "Business":
			open_business()
		elif target.name == "GunShop":
			buy_gun()
		elif target.name == "ClothesShop":
			buy_clothes()
		elif target.name == "CarShop":
			buy_car()
		elif target.name == "Rent":
			rent_apartment()
		elif target.name == "Bed":
			sleep_in_bed()

func go_to_school():
	if hunger < 20 or health < 20:
		print("Ты слишком слаб для школы.")
		return
	
	print("=== ТЫ В ШКОЛЕ ===")
	print("Расписание:")
	print("1. Математика (8:00)")
	print("2. Русский язык (9:30)")
	print("3. Физкультура (11:00)")
	print("Ты отучился весь день. Оценка повысилась.")
	grade += 1
	hunger -= 30
	await get_tree().create_timer(3.0).timeout
	print("Ты вышел из школы.")

func buy_gun():
	if money >= 2000:
		money -= 2000
		has_gun = true

func rob_shop():
	print("Ты грабишь магазин!")
	await get_tree().create_timer(3.0).timeout
	money += 1000
	wanted = 3
	await get_tree().create_timer(5.0).timeout
	if wanted > 0:
		go_to_jail()

func buy_clothes():
	if money >= 1000:
		money -= 1000
		reputation += 1
		if not has_weapon and money >= 500:
			money -= 500
			has_weapon = true

func talk_to_mom():
	if grade < 3:
		health -= 20
	else:
		money += 200

func enter_car(car):
	in_car = true
	current_car = car
	car.is_occupied = true
	
	if car.get_meta("owned", false):
		wanted = 0
	else:
		wanted = 3
	
	camera.reparent(car)
	camera.position = Vector3(0, 1.5, 0)
	
	await get_tree().create_timer(5.0).timeout
	if wanted > 0:
		go_to_jail()

func exit_car():
	in_car = false
	if current_car:
		current_car.is_occupied = false
		camera.reparent(self)
		camera.position = Vector3(0, 0.5, 0)
		global_position = current_car.global_position + Vector3(2, 0, 0)
		current_car = null

func open_business():
	if money >= 5000:
		money -= 5000
		has_business = true

func buy_car():
	if money >= 3000:
		money -= 3000
		var car = get_parent().get_node("Car")
		if car:
			car.set_meta("owned", true)

func rent_apartment():
	if not has_apartment and money >= 2000:
		money -= 2000
		has_apartment = true

func sleep_in_bed():
	if has_apartment:
		health = 100
		hunger = 100

func call_taxi():
	if money >= 200:
		money -= 200
		global_position = Vector3(0, 2, 0)

func call_police():
	wanted = 0

func pay_bribe():
	if wanted > 0 and money >= 500:
		money -= 500
		wanted = 0

func go_to_jail():
	in_jail = true
	if money >= 500 and wanted > 0:
		await get_tree().create_timer(5.0).timeout
		if wanted == 0:
			in_jail = false
			return
	
	money -= 1000
	if money < 0: money = 0
	health = 100
	hunger = 100
	wanted = 0
	if in_car: exit_car()
	in_jail = false

func buy_food():
	if money >= 100:
		money -= 100
		food += 1

func eat_food():
	if food > 0:
		food -= 1
		hunger += 30
		if hunger > 100: hunger = 100

func save_game():
	var save_dict = {
		"money": money, "health": health, "hunger": hunger, "food": food,
		"grade": grade, "reputation": reputation, "has_business": has_business,
		"has_apartment": has_apartment, "has_weapon": has_weapon, "has_gun": has_gun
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
			has_business = data.get("has_business", false)
			has_apartment = data.get("has_apartment", false)
			has_weapon = data.get("has_weapon", false)
			has_gun = data.get("has_gun", false)
