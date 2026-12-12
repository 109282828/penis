extends CharacterBody3D

var health = 100.0
var is_dead = false
var is_crawling = false
var crawl_speed = 1.5
var blood_trail_timer = 0.0

func _ready():
	var col = CollisionShape3D.new()
	var shape = CapsuleShape3D.new()
	col.shape = shape
	add_child(col)

func _physics_process(delta):
	# Если ранен в ногу - ползет
	if is_crawling and not is_dead:
		# Ползем в случайном направлении (имитация агонии)
		var dir = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
		velocity = dir * crawl_speed
		move_and_slide()
		
		# Оставляем след крови
		blood_trail_timer -= delta
		if blood_trail_timer <= 0:
			blood_trail_timer = 0.5
			spawn_blood_puddle(global_position)

func take_damage(amount: float, force: Vector3 = Vector3.ZERO, body_part: String = "body"):
	if is_dead: return
	health -= amount
	
	# Брызги крови при попадании
	spawn_blood_splatter()
	
	# Если попали в ногу и он еще жив - падает и ползет
	if body_part == "leg" and health > 0:
		is_crawling = true
		print("Ты попал в ногу! Человек упал и ползет, оставляя след крови.")
		return # Он не умирает сразу
		
	if health <= 0:
		die(force)

func spawn_blood_splatter():
	var particles = GPUParticles3D.new()
	particles.amount = 25
	particles.lifetime = 1.5
	particles.one_shot = true
	particles.explosiveness = 1.0
	var p_mat = StandardMaterial3D.new()
	p_mat.albedo_color = Color(0.8, 0.0, 0.0, 1.0)
	p_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var p_mesh = SphereMesh.new()
	p_mesh.material = p_mat
	p_mesh.radius = 0.05
	particles.draw_pass_1 = p_mesh
	get_parent().add_child(particles)
	particles.global_position = global_position + Vector3(0, 1.2, 0)
	await get_tree().create_timer(1.5).timeout
	particles.queue_free()

func spawn_blood_puddle(pos: Vector3):
	# Оставляем лужу на земле
	var puddle = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(0.5, 0.5)
	puddle.mesh = plane
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.6, 0, 0, 0.8)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	puddle.material_override = mat
	get_parent().add_child(puddle)
	puddle.global_position = Vector3(pos.x, 0.05, pos.z)
	
	# Лужа исчезает через 10 секунд
	await get_tree().create_timer(10.0).timeout
	puddle.queue_free()

func die(force: Vector3):
	is_dead = true
	print("NPC умер. Рэгдолл отлетает!")
	
	# Лужа под трупом
	spawn_blood_puddle(global_position)
	
	# Создаем физическое тело (Ragdoll)
	var ragdoll = RigidBody3D.new()
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(0.6, 1.8, 0.4)
	mesh.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.8, 0.1, 0.1)
	mesh.material_override = mat
	ragdoll.add_child(mesh)
	
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(0.6, 1.8, 0.4)
	col.shape = shape
	ragdoll.add_child(col)
	
	get_parent().add_child(ragdoll)
	ragdoll.global_position = global_position
	
	if force != Vector3.ZERO:
		ragdoll.apply_impulse(force)
	else:
		ragdoll.apply_impulse(Vector3(randf_range(-2, 2), 5, randf_range(-2, 2)))
	
	queue_free()
