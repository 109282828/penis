extends CharacterBody3D

var health = 100.0
var is_dead = false

func _ready():
	# Добавляем коллизию (капсулу), чтобы машина могла в него врезаться
	var col = CollisionShape3D.new()
	var shape = CapsuleShape3D.new()
	shape.radius = 0.4
	shape.height = 1.8
	col.shape = shape
	col.position.y = 0.9
	add_child(col)

func take_damage(amount: float, force: Vector3 = Vector3.ZERO):
	if is_dead: return
	health -= amount
	
	# Спавним брызги крови
	spawn_blood()
	
	if health <= 0:
		die(force)

func spawn_blood():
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
	p_mesh.height = 0.1
	
	particles.draw_pass_1 = p_mesh
	get_parent().add_child(particles)
	particles.global_position = global_position + Vector3(0, 1.2, 0)
	
	await get_tree().create_timer(1.5).timeout
	particles.queue_free()

func die(force: Vector3):
	is_dead = true
	print("NPC отлетел и умер!")
	
	# Создаем физическое тело (Ragdoll), чтобы он красиво отлетел
	var ragdoll = RigidBody3D.new()
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(0.6, 1.8, 0.4)
	mesh.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.8, 0.1, 0.1) # Красный (в крови)
	mesh.material_override = mat
	ragdoll.add_child(mesh)
	
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(0.6, 1.8, 0.4)
	col.shape = shape
	ragdoll.add_child(col)
	
	get_parent().add_child(ragdoll)
	ragdoll.global_position = global_position
	
	# Даем импульс (сила удара от машины)
	if force != Vector3.ZERO:
		ragdoll.apply_impulse(force)
	else:
		ragdoll.apply_impulse(Vector3(randf_range(-2, 2), 5, randf_range(-2, 2)))
	
	# Удаляем тело NPC (он превратился в рэгдолл)
	queue_free()
