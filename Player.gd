extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var money = 1000
var wanted = 0

func _ready():
	camera = get_node_or_null("Camera3D")
	
	# Если это не наш игрок, отключаем физику (управляется по сети)
	if not is_multiplayer_authority():
		set_physics_process(false)

func _physics_process(delta):
	if not is_multiplayer_authority():
		return # Управляем только своим игроком
	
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
	
	# Отправляем позицию на сервер
	if multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
		sync_position.rpc(global_position, rotation.y)

@rpc("any_peer", "unreliable")
func sync_position(pos: Vector3, rot_y: float):
	if not is_multiplayer_authority():
		global_position = global_position.lerp(pos, 0.2) # Плавное движение
		rotation.y = rot_y

func _input(event):
	if is_multiplayer_authority() and event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)
