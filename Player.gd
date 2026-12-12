extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var money = 1000
var wanted = 0
var grade = 5
var in_house = false

func _ready():
	camera = $Camera3D
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta):
	if not in_house:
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

func interact():
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 3.0)
	query.exclude = [self.get_rid()]
	var result = space_state.intersect_ray(query)
	
	if result:
		var target = result.collider
		if target.name == "HomeDoor":
			in_house = true
			print("Ты зашел домой. Иди спать.")
			global_position = Vector3(0, 100, 0) # Телепорт в дом
		elif target.name == "Bed" and in_house:
			sleep()
		elif target.name == "Mom":
			talk_to_mom()

func sleep():
	print("Ты поспал. Наступило утро.")
	health = 100
	in_house = false
	global_position = Vector3(0, 2, 5) # Возврат на улицу
	get_parent().game_time = 8.0 # Сброс на утро

func talk_to_mom():
	if grade < 3:
		print("Мама: Ты опять двоечник! Получай ремнем!")
		health -= 20
	else:
		print("Мама: Молодец, сынок!")
