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
var work_location = Vector3.ZERO

# ВЗЛОМ
var in_apartment = false
var loot_bag = [] 
var is_hacking = false

# ОРУЖИЕ
var has_weapon = false
var has_gun = false

func _ready():
	camera = $Camera3D
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	# UI взлома
	var lock_ui = CanvasLayer.new()
	lock_ui.set_script(load("res://Lockpick.gd"))
	lock_ui.name = "LockpickUI"
	add_child(lock_ui)
	
	# Телефон
	var phone = Node3D.new()
	phone.set_script(load("res://Phone.gd"))
	phone.name = "Phone"
	add_child(phone)
	
	# Инвентарь
	var inv_ui = CanvasLayer.new()
	inv_ui.set_script(load("res://InventoryUI.gd"))
	add_child(inv_ui)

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

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)
		
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not in_jail and not in_apartment:
			use_item()

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		interact()
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_B and in_apartment:
			exit_apartment()
		if event.keycode == KEY_1: current_slot = 0
		elif event.keycode == KEY_2: current_slot = 1
		elif event.keycode == KEY_3: current_slot = 2

func use_item():
	if current_slot == 0:
		punch()
	elif current_slot == 1:
		print("Ты куришь...")
	elif current_slot == 2 and has_weapon:
		print("Ты ударил битой!")

func punch():
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 2.0)
	var result = space_state.intersect_ray(query)
	if result:
		var target = result.collider
		if target.has_method("take_damage"):
			target.take_damage(50)
			print("Ты ударил NPC! Здоровье упало.")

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
			get_node("LockpickUI").start_pick()
		elif target.name == "Loot" and in_apartment:
			loot_bag.append(target.get_meta("item_name", "Хлам"))
			print("Ты взял: ", target.get_meta("item_name", "Хлам"))
			target.queue_free()
		elif target.name == "PawnShopDoor":
			sell_loot()
		elif target.name == "GunShopDoor":
			buy_weapon()

func sell_loot():
	if loot_bag.size() > 0:
		var total_money = 0
		for item in loot_bag:
			total_money += 300
		money += total_money
		print("Ты продал лут на сумму: ", total_money, " Р.")
		loot_bag.clear()
	else:
		print("У тебя нет вещей для продажи.")

func buy_weapon():
	if money >= 500 and not has_weapon:
		money -= 500
		has_weapon = true
		print("Ты купил биту за 500 Р.")
	else:
		print("Не хватает денег или оружие уже есть.")

func enter_apartment():
	is_hacking = false
	in_apartment = true
	print("Ты внутри квартиры.")
	global_position = Vector3(0, 100, 0) 

func exit_apartment():
	in_apartment = false
	print("Ты вышел из квартиры.")
	global_position = Vector3(-50, 2, -50) 
