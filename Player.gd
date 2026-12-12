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

var in_car = false
var current_car = null
var in_toilet = false
var is_smoking = false
var smoke_timer = 0.0
var is_hidden = false
var is_dead = false
var job_system: Node
var save_system: Node

const FOOD_PRICE = 300
const CAR_PRICE = 50000
const RENT_PRICE = 3000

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
		
	# ГОЛОД
	hunger -= 0.5 * delta
	if hunger <= 0:
		hunger = 0
		health -= 1.0 * delta
		if health <= 0 and not is_dead:
			die()

func _input(event):
	if event is InputEventMouseMotion and not in_car and not is_dead:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		interact()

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
			if money >= FOOD_PRICE:
				money -= FOOD_PRICE
				hunger = min(100.0, hunger + 30.0)
				print("Ты купил еду за ", FOOD_PRICE, " Р. Голод: ", int(hunger))
			else:
				print("Не хватает денег на еду (нужно ", FOOD_PRICE, " Р)!")
				
		elif target.name == "CarShop":
			if money >= CAR_PRICE and not has_car:
				money -= CAR_PRICE
				has_car = true
				print("Ты купил машину за ", CAR_PRICE, " Р!")
				var car_scene = load("res://models/car.glb").instantiate()
				car_scene.position = global_position + Vector3(3, 0, 0)
				car_scene.set_script(load("res://CarSystem.gd"))
				get_parent().add_child(car_scene)
			elif has_car:
				print("У тебя уже есть машина!")
			else:
				print("Не хватает денег на машину (нужно ", CAR_PRICE, " Р)!")
				
		elif target.name == "Mall":
			if target.has_method("interact"):
				target.interact()
				
		elif target.name == "ToiletDoor":
			in_toilet = not in_toilet
			print("Ты зашел в туалет." if in_toilet else "Ты вышел из туалета.")
			
		elif target.name == "RentDoor":
			# Аренда квартиры
			if not has_apartment and money >= RENT_PRICE:
				money -= RENT_PRICE
				has_apartment = true
				print("Ты снял квартиру за ", RENT_PRICE, " Р!")
			elif has_apartment:
				print("У тебя уже есть квартира!")
			else:
				print("Не хватает денег на аренду (нужно ", RENT_PRICE, " Р)!")
				
		elif target.name == "Bed" and has_apartment:
			# Сон
			health = 100
			hunger = 100
			print("Ты поспал в кровати. Здоровье и голод восстановлены!")
			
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
