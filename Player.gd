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
	var lock_ui = CanvasLayer.new()
	lock_ui.set_script(load("res://Lockpick.gd"))
	lock_ui.name = "LockpickUI"
	add_child(lock_ui)

func _physics_process(delta):
	if not in_jail and not in_apartment:
		# Ходьба / Езда (стандартный код)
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
			# Велик
			pass

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)
		
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not in_jail and not in_apartment:
			use_item()

func go_to_jail():
	in_jail = true
	wanted = 0
	print("=== ТЕБЯ АРЕСТОВАЛИ ===")
	print("Ты в участке. Мама приедет через 2 минуты...")
	global_position = Vector3(9999, 0, 9999) # Телепорт в "тюрьму"
	
	# Ждем 2 минуты
	await get_tree().create_timer(120.0).timeout
	
	in_jail = false
	print("Мама забрала тебя домой.")
	global_position = Vector3(0, 2, 5) # Возврат домой
	health -= 20
	print("Дома мама тебя отпиздила ремнем! Здоровье: ", health)
