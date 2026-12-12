extends CharacterBody3D

var player_ref = null
var speed = 2.0
var is_fighting = false
var attack_cooldown = 0.0

func _ready():
	# Ищем игрока в сцене
	player_ref = get_parent().get_node_or_null("Player")
	# Через 3 секунды зек начинает драку
	await get_tree().create_timer(3.0).timeout
	is_fighting = true
	print("Зек: Эй, ты, новенький! Иди сюда!")

func _physics_process(delta):
	if is_fighting and player_ref:
		var dir = (player_ref.global_position - global_position).normalized()
		velocity = dir * speed
		move_and_slide()
		look_at(player_ref.global_position, Vector3.UP)
		
		if global_position.distance_to(player_ref.global_position) < 1.5:
			attack_cooldown -= delta
			if attack_cooldown <= 0:
				player_ref.health -= 10
				attack_cooldown = 1.5
				print("Зек ударил тебя! Здоровье: ", player_ref.health)
