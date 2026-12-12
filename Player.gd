extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var hunger = 100.0
var money = 500
var wanted = 0
var has_car = false
var has_apartment = false
var has_business = false
var business_timer = 0.0

# ОРУЖИЕ
var has_bat = false
var has_gun = false

# ПРОКАЧКА
var level = 1
var exp = 0.0

var in_car = false
var current_car = null
var in_toilet = false
var is_smoking = false
var smoke_timer = 0.0
var is_hidden = false
var is_dead = false
var job_system: Node
var save_system: Node

func _ready():
	camera = $Camera3D
	
	save_system = Node.new()
	save_system.set_script(load("res://SaveSystem.gd"))
	add_child(save_system)
	save_system.load_game(self)
	
	var stats_ui = CanvasLayer.new()
	stats_ui.set_script(load("res://StatsUI.gd"))
	add_child(stats_ui)
	
	var fade = CanvasLayer.new()
	fade.set_script(load("res://FadeScreen.gd"))
	add_child(fade)
	
	job_system = Node.new()
	job_system.set_script(load("res://JobSystem.gd"))
	add_child(job_system)

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_system.save_game(self)
		get_tree().quit()

func _physics_process(delta):
	if is_dead: return
	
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
		if health <= 0 and not is_dead:
			die()
			
	# ПАССИВНЫЙ ДОХОД ОТ БИЗНЕСА
	if has_business:
		business_timer += delta
		if business_timer >= 60.0: # Раз в минуту
			money += 500 + (level * 100) # Чем выше уровень, тем больше доход
			business_timer = 0.0
			print("Бизнес принес доход: +", 500 + (level * 100), " Р")

func _input(event):
	if event is InputEventMouseMotion and not in_car and not is_dead:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		interact()
	if event is InputEventKey and event.pressed and event.keycode == KEY_C:
		start_smoking()

func start_smoking():
	if not is_smoking:
		is_smoking = true
		smoke_timer = 10.0
		print("Ты закурил...")

func interact():
	if is_dead: return
	
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 3.0)
	query.exclude = [self.get_rid()]
	var result = space_state.intersect_ray(query)
	
	if result:
		var target = result.collider
		
		if target.name.to_lower().contains("car") and not in_car:
			enter_car(target)
		elif target.name == "Shop":
			if money >= 300:
				money -= 300
				hunger = min(100.0, hunger + 30.0)
				print("Ты купил еду. Голод: ", int(hunger))
		elif target.name == "CarShop":
			if money >= 50000 and not has_car:
				money -= 50000
				has_car = true
				var car_scene = load("res://models/car.glb").instantiate()
				car_scene.position = global_position + Vector3(3, 0, 0)
				car_scene.set_script(load("res://CarSystem.gd"))
				get_parent().add_child(car_scene)
		elif target.name == "Business":
			if money >= 10000 and not has_business:
				money -= 10000
				has_business = true
				print("Ты купил бизнес! Теперь он приносит пассивный доход.")
		elif target.name == "GunShop":
			# Оружейный магазин
			if money >= 500 and not has_bat:
				money -= 500
				has_bat = true
				print("Ты купил биту за 500 Р!")
			elif money >= 2000 and has_bat and not has_gun:
				money -= 2000
				has_gun = true
				print("Ты купил пистолет за 2000 Р!")
		elif target.name == "Gym":
			# Качалка (прокачка)
			if money >= 1000 and exp >= 100:
				money -= 1000
				exp -= 100
				level += 1
				health += 20
				print("Ты прокачался! Уровень: ", level)
			else:
				print("Не хватает денег или опыта!")
		elif target.name == "Mall":
			if target.has_method("interact"):
				target.interact()
		elif target.name == "RentDoor":
			if not has_apartment and money >= 3000:
				money -= 3000
				has_apartment = true
				print("Ты снял квартиру!")
		elif target.name == "Bed" and has_apartment:
			health = 100
			hunger = 100
			print("Ты поспал.")
		elif target.name == "Hospital":
			if target.has_method("interact"):
				target.interact()
		elif target.name == "PoliceStation":
			if target.has_method("interact"):
				target.interact()
		elif target.name.to_lower().contains("job"):
			job_system.start_job("Курьер", 500)

func enter_car(car):
	in_car = true
	current_car = car
	car.is_occupied = true
	camera.reparent(car)
	camera.position = Vector3(0, 1.5, 0)

func die():
	is_dead = true
	await get_tree().create_timer(2.0).timeout
	health = 100
	hunger = 100
	is_dead = false
	global_position = Vector3(0, 2, 50)

func go_to_jail():
	global_position = Vector3(500, 2, 500)
