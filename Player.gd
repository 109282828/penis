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
var has_bat = false
var has_gun = false
var level = 1
var exp = 0.0
var police_called = false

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
	
	# СПАВН В КВАРТИРЕ (координаты дома)
	global_position = Vector3(0, 2, 45)
	
	save_system = Node.new()
	save_system.set_script(load("res://SaveSystem.gd"))
	add_child(save_system)
	save_system.load_game(self)
	
	# HUD (Карта, здоровье)
	var hud = CanvasLayer.new()
	hud.set_script(load("res://HUD.gd"))
	add_child(hud)
	
	# Телефон
	var phone = CanvasLayer.new()
	phone.set_script(load("res://PhoneSystem.gd"))
	add_child(phone)
	
	# Пауза
	var pause = CanvasLayer.new()
	pause.set_script(load("res://PauseMenu.gd"))
	add_child(pause)
	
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
		if not is_on_floor(): velocity.y -= 9.8 * delta
		if Input.is_action_just_pressed("ui_accept") and is_on_floor(): velocity.y = JUMP_VELOCITY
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
		if health <= 0 and not is_dead: die()
			
	if has_business:
		business_timer += delta
		if business_timer >= 60.0:
			money += 500 + (level * 100)
			business_timer = 0.0

	if wanted > 0 and not police_called:
		var spawner = get_parent().get_node_or_null("Spawner")
		if spawner:
			spawner.spawn_police(self)
			police_called = true
	elif wanted == 0:
		police_called = false

func _input(event):
	if event is InputEventMouseMotion and not in_car and not is_dead and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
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
		elif target.name == "SchoolDoor":
			get_tree().change_scene_to_file("res://SchoolInterior.tscn")
		elif target.name == "Desk":
			var school = get_parent()
			if school.has_method("start_test"): school.start_test()
		# ... остальной код interact() оставляешь как было ...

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
	# РЕСПАВН У БОЛЬНИЦЫ
	global_position = Vector3(-180, 2, 200)
	print("Ты очнулся у больницы.")

func go_to_jail():
	get_tree().change_scene_to_file("res://PrisonInterior.tscn")
