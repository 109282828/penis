extends CharacterBody3D

var health = 50
var is_mom = false
var is_panic = false
var panic_speed = 4.0

func _ready():
	if name == "Mom":
		is_mom = true
		health = 100

func _physics_process(delta):
	if is_panic:
		# Убегаем от игрока
		var player = get_parent().get_node("Player")
		if player:
			var direction = (global_position - player.global_position).normalized()
			velocity = direction * panic_speed
			move_and_slide()

func take_damage(amount):
	health -= amount
	if health <= 0:
		die()

func die():
	queue_free()
