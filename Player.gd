extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var money = 1000
var wanted = 0
var grade = 5
var in_apartment = false
var loot_bag = []

func _ready():
	camera = $Camera3D
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	# UI взлома
	var lock_ui = CanvasLayer.new()
	lock_ui.set_script(load("res://Lockpick.gd"))
	lock_ui.name = "LockpickUI"
	add_child(lock_ui)

func _physics_process(delta):
	if not in_jail and not in_apartment:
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

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		interact()
	if event is InputEventKey and event.pressed and event.keycode == KEY_B and in_apartment:
		exit_apartment()

func interact():
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 3.0)
	query.exclude = [self.get_rid()]
	var result = space_state.intersect_ray(query)
	
	if result:
		var target = result.collider
		if target.name == "ApartmentDoor":
			get_node("LockpickUI").start_pick()
		elif target.name == "Loot" and in_apartment:
			loot_bag.append(target.get_meta("item_name", "Хлам"))
			print("Ты взял: ", target.get_meta("item_name", "Хлам"))
			target.queue_free()

func enter_apartment():
	in_apartment = true
	print("Ты внутри квартиры.")
	global_position = Vector3(0, 100, 0) # Телепорт в интерьер

func exit_apartment():
	in_apartment = false
	print("Ты вышел из квартиры.")
	global_position = Vector3(-50, 2, -50) # Возврат к двери
