extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var money = 500
var wanted = 0

var in_car = false
var current_car = null

func _ready():
	camera = $Camera3D
	# Создаем затемнение при входе в дом/машину
	var fade = CanvasLayer.new()
	fade.set_script(load("res://FadeScreen.gd"))
	add_child(fade)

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

func _input(event):
	if event is InputEventMouseMotion and not in_car:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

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
		
		# Если это машина
		if target.name.to_lower().contains("car") and not in_car:
			enter_car(target)

func enter_car(car):
	in_car = true
	current_car = car
	car.is_occupied = true
	
	# Открываем дверь машины (если она есть в модели)
	var door = car.find_child("Door", true, false)
	if door:
		var tween = create_tween()
		tween.tween_property(door, "rotation:y", door.rotation.y - 1.0, 0.3)
	
	# Пересаживаем камеру в машину
	camera.reparent(car)
	camera.position = Vector3(0, 1.5, 0)
	
	print("Ты угнал машину!")
