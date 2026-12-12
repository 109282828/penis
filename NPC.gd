extends CharacterBody3D

var health = 50
var is_mom = false
var is_panic = false
var panic_speed = 6.0
var walk_speed = 2.0
var walk_timer = 0.0
var walk_direction = Vector3.ZERO

func _ready():
	if name == "Mom":
		is_mom = true
		health = 100
	else:
		# Задаем случайное начальное направление для прогулки
		randomize_walk()

func _physics_process(delta):
	if is_panic:
		# Убегаем от игрока, если он с оружием
		var player = get_parent().get_node("Player")
		if player:
			var direction = (global_position - player.global_position).normalized()
			velocity = direction * panic_speed
			move_and_slide()
	else:
		if not is_mom:
			# Обычная прогулка (рандомное блуждание)
			walk_timer -= delta
			if walk_timer <= 0:
				randomize_walk()
			
			velocity = walk_direction * walk_speed
			move_and_slide()

func randomize_walk():
	# Генерируем случайное направление (по X и Z)
	walk_direction = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
	# Меняем направление каждые 2-4 секунды
	walk_timer = randf_range(2.0, 4.0)
	# Поворачиваем NPC в сторону движения
	if walk_direction != Vector3.ZERO:
		look_at(global_position + walk_direction, Vector3.UP)

func take_damage(amount):
	health -= amount
	if health <= 0:
		die()

func die():
	queue_free()
