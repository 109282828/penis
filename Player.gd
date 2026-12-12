extends CharacterBody3D

const SPEED = 5.0
const BIKE_SPEED = 15.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var hunger = 100.0
var food = 0
var money = 1000
var wanted = 0
var in_jail = false
var grade = 5
var reputation = 0

var on_bike = false
var current_bike = null
var in_school_building = false
var in_classroom = false
var is_seated = false

func _ready():
	camera = $Camera3D
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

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
		if not is_on_floor():
			velocity.y -= 9.8 * delta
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
			current_bike.rotation.y = rotation.y

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		interact()

func interact():
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 3.0)
	query.exclude = [self.get_rid()]
	var result = space_state.intersect_ray(query)
	
	if result:
		var target = result.collider
		if target.name == "Bike":
			ride_bike(target)
		elif target.name == "SchoolDoor":
			enter_school()
		elif target.name == "ApartmentDoor":
			rob_apartment()
		elif target.name == "LombardDoor":
			sell_loot()

func enter_school():
	print("Ты зашел в школу.")
	# Загружаем сцену коридора
	get_tree().change_scene_to_file("res://SchoolInterior.tscn")

func ride_bike(bike):
	if not on_bike:
		on_bike = true
		current_bike = bike
	else:
		on_bike = false
		current_bike = null
