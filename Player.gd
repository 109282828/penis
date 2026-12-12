extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var mouse_sensitivity = 0.002
var camera: Camera3D

var health = 100.0
var hunger = 100.0
var food = 0
var money = 500
var wanted = 0
var in_jail = false
var grade = 5 # Оценки в школе

func _ready():
	camera = $Camera3D
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

func _physics_process(delta):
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
	
	hunger -= 0.5 * delta
	if hunger <= 0:
		hunger = 0
		health -= 1.0 * delta
	
	if health < 100 and hunger > 20:
		health += 0.1 * delta
		if health > 100: health = 100

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		interact()
	if event is InputEventKey and event.pressed and event.keycode == KEY_F:
		eat_food()
	if event is InputEventKey and event.pressed and event.keycode == KEY_T:
		call_police()

func interact():
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 3.0)
	query.exclude = [self.get_rid()]
	var result = space_state.intersect_ray(query)
	
	if result:
		var target = result.collider
		if target.has_method("take_damage"):
			target.take_damage(20)
			wanted = 2
			print("Ты ударил NPC! Полиция в пути.")
			await get_tree().create_timer(5.0).timeout
			if wanted > 0:
				go_to_jail()
		elif target.name == "Car":
			steal_car()
		elif target.name == "Shop":
			buy_food()
		elif target.name == "School":
			go_to_school()

func go_to_school():
	if hunger < 20 or health < 20:
		print("Ты слишком слаб для школы.")
		return
	print("Ты пошел в школу. Оценка: ", grade)
	if grade < 2:
		print("Мама будет ругаться.")
		health -= 10
	else:
		print("Ты молодец. Мама довольна.")

func call_police():
	print("Ты достал телефон и вызвал полицию.")
	wanted = 0
	print("Розыск сброшен.")

func steal_car():
	wanted = 3
	print("Ты угнал машину! Полиция в пути.")
	await get_tree().create_timer(5.0).timeout
	if wanted > 0:
		go_to_jail()

func go_to_jail():
	in_jail = true
	print("ТЫ В ТЮРЬМЕ. Штраф 1000Р или взятка 500Р")
	# Выбор: взятка или штраф
	money -= 1000
	if money < 0: money = 0
	health = 100
	hunger = 100
	wanted = 0
	in_jail = false
	print("Вышел из тюрьмы. Остаток денег: ", money)

func buy_food():
	if money >= 100:
		money -= 100
		food += 1
		print("Ты купил еду. Еды: ", food)
	else:
		print("Не хватает денег на еду!")

func eat_food():
	if food > 0:
		food -= 1
		hunger += 30
		if hunger > 100: hunger = 100
		print("Ты поел. Голод: ", hunger)
	else:
		print("У тебя нет еды!")
