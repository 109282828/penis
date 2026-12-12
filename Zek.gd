extends CharacterBody3D

var player_ref = null
var speed = 2.0
var is_fighting = false
var attack_cooldown = 0.0

func _physics_process(delta):
	if is_fighting and player_ref:
		# Идем к игроку
		var dir = (player_ref.global_position - global_position).normalized()
		velocity = dir * speed
		move_and_slide()
		look_at(player_ref.global_position, Vector3.UP)
		
		# Атака
		if global_position.distance_to(player_ref.global_position) < 1.5:
			attack_cooldown -= delta
			if attack_cooldown <= 0:
				attack_player()
				attack_cooldown = 1.5 # Бьет раз в 1.5 секунды

func attack_player():
	if player_ref:
		player_ref.health -= 10
		print("Зек ударил тебя! Здоровье: ", player_ref.health)
		
		# Если игрок умер, выкидываем из тюрьмы
		if player_ref.health <= 0:
			print("Тебя отпиздили до потери сознания. Мама забирает тебя.")
			player_ref.health = 50
			player_ref.in_jail = false
			player_ref.global_position = Vector3(0, 2, 5) # Домой
			get_parent().queue_free() # Закрываем тюрьму
