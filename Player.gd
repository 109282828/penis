extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var money = 500
var wanted = 0

func _ready():
	camera = $Camera3D
	# Добавляем меню паузы
	var pause_menu = CanvasLayer.new()
	pause_menu.set_script(load("res://PauseMenu.gd"))
	pause_menu.name = "PauseMenu"
	add_child(pause_menu)

func _physics_process(delta):
	if get_tree().paused: return # Не двигаемся на паузе
	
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
	if get_tree().paused: return
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED and event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)
