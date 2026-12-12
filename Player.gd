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
var in_toilet = false
var is_smoking = false
var smoke_timer = 0.0
var is_hidden = false

func _ready():
	camera = $Camera3D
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
		
	if is_smoking:
		smoke_timer -= delta
		if smoke_timer <= 0:
			is_smoking = false
			if in_toilet and not is_hidden:
				caught_by_principal()

func _input(event):
	if event is InputEventMouseMotion and not in_car:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)
		
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and not in_car:
		shoot()

func shoot():
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 100)
	query.exclude = [self.get_rid()]
	var result = space_state.intersect_ray(query)
	
	if result:
		var target = result.collider
		var hit_pos = result.position
		
		if target.has_method("take_damage"):
			# Проверяем, нажата ли кнопка Shift (стрельба по ногам)
			var body_part = "body"
			if Input.is_key_pressed(KEY_SHIFT):
				body_part = "leg"
			
			target.take_damage(30, -camera.global_transform.basis.z * 5, body_part)
			wanted += 1 # За убийство/стрельбу дают розыск
			print("Ты выстрелил! Розыск: ", wanted)
		elif target.name.to_lower().contains("window"):
			var car = target.get_parent()
			if car.has_method("shoot_window"):
				car.shoot_window()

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
