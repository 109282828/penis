extends CharacterBody3D

var health = 100.0
var is_dead = false
var blood_particles_scene = null
var body_part_scene = null

func _ready():
	# Загружаем сцены (если они есть в проекте)
	if ResourceLoader.exists("res://BloodParticles.tscn"):
		blood_particles_scene = load("res://BloodParticles.tscn")
	if ResourceLoader.exists("res://BodyPart.tscn"):
		body_part_scene = load("res://BodyPart.tscn")

func take_damage(amount):
	if is_dead: return
	health -= amount
	
	# Если еще жив, но получил урон - брызгаем кровью
	if health > 0 and blood_particles_scene:
		spawn_blood()
	elif health <= 0:
		die()

func spawn_blood():
	var blood = blood_particles_scene.instantiate()
	get_parent().add_child(blood)
	blood.global_position = global_position + Vector3(0, 1.5, 0) # На уровне груди
	# Удаляем частицы через 2 секунды
	await get_tree().create_timer(2.0).timeout
	blood.queue_free()

func die():
	is_dead = true
	print("NPC мертв. Расчлененка!")
	
	# Спавним кровь
	spawn_blood()
	
	# Отлетают части тела (голова и рука)
	if body_part_scene:
		for i in range(2): # 2 куска
			var part = body_part_scene.instantiate()
			get_parent().add_child(part)
			part.global_position = global_position + Vector3(0, 1.5, 0)
			
			# Даем случайный импульс (чтобы отлетело в сторону)
			var dir = Vector3(randf_range(-1, 1), randf_range(0.5, 1), randf_range(-1, 1)).normalized()
			part.apply_impulse(dir * 10.0) # Импульс для RigidBody3D
	
	# Удаляем тело NPC
	queue_free()
