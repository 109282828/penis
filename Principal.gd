extends CharacterBody3D

var player_ref = null
var target_pos = Vector3.ZERO
var speed = 3.0
var wait_timer = 0.0
var is_waiting = false

func _ready():
	player_ref = get_parent().get_node_or_null("Player")
	pick_new_target()

func _physics_process(delta):
	# Если директор куда-то идет
	if not is_waiting:
		var dir = (target_pos - global_position).normalized()
		velocity = dir * speed
		move_and_slide()
		look_at(target_pos, Vector3.UP)
		
		# Если дошел до точки - стоит и смотрит
		if global_position.distance_to(target_pos) < 1.0:
			is_waiting = true
			wait_timer = randf_range(3.0, 6.0)
			
		# ПРОВЕРКА НА КУРЕНИЕ В ТУАЛЕТЕ
		if player_ref and player_ref.is_smoking and player_ref.in_toilet:
			var dist = global_position.distance_to(player_ref.global_position)
			# Если директор рядом с туалетом и игрок не спрятался
			if dist < 10.0 and not player_ref.is_hidden:
				var catch_dir = (player_ref.global_position - global_position).normalized()
				velocity = catch_dir * (speed * 1.5) # Ускоряется
				move_and_slide()
				if dist < 2.0:
					player_ref.caught_by_principal()
					queue_free()
	else:
		# Стоит на месте
		velocity = Vector3.ZERO
		wait_timer -= delta
		if wait_timer <= 0:
			is_waiting = false
			pick_new_target()

func pick_new_target():
	# Выбирает случайную точку в школе
	target_pos = Vector3(randf_range(-15, 15), 1, randf_range(-15, 15))
