extends Node

func shoot(origin: Vector3, direction: Vector3, shooter):
	var space_state = shooter.get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(origin, origin + direction * 100)
	query.exclude = [shooter.get_rid()]
	var result = space_state.intersect_ray(query)
	
	if result:
		var target = result.collider
		var hit_pos = result.position
		
		# Попали в NPC
		if target.has_method("take_damage"):
			target.take_damage(30, direction * 5)
		# Попали в машину (оставляем вмятину)
		elif target.name.begins_with("Car"):
			print("Пуля оставила вмятину на машине!")
			# Спавним маленькую черную точку на месте попадания
			var bullet_hole = MeshInstance3D.new()
			var plane = PlaneMesh.new()
			plane.size = Vector2(0.1, 0.1)
			bullet_hole.mesh = plane
			var mat = StandardMaterial3D.new()
			mat.albedo_color = Color(0, 0, 0)
			bullet_hole.material_override = mat
			target.add_child(bullet_hole)
			bullet_hole.global_position = hit_pos
