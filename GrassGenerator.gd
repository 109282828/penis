extends Node3D

func generate_grass(model: PackedScene, area_size: float, count: int):
	if not model:
		print("Модель травы не загружена!")
		return
		
	# Создаем MultiMesh для оптимизации (чтобы 3000 кустов не лагали)
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	
	# Берем меш из твоей модели (первый попавшийся)
	var mesh_inst = model.instantiate().get_child(0)
	if mesh_inst and mesh_inst is MeshInstance3D:
		mm.mesh = mesh_inst.mesh
	else:
		print("Не удалось найти меш в модели травы")
		return
	
	mm.instance_count = count
	
	# Расставляем траву
	for i in range(count):
		var transform = Transform3D()
		var x = randf_range(-area_size, area_size)
		var z = randf_range(-area_size, area_size)
		transform.origin = Vector3(x, 0, z)
		
		# Случайный поворот и размер
		transform = transform.rotated(Vector3.UP, randf_range(0, PI * 2))
		var s = randf_range(0.5, 1.2) # Разный размер кустов
		transform = transform.scaled(Vector3(s, s, s))
		
		mm.set_instance_transform(i, transform)
	
	var mmi = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	add_child(mmi)
	print("Сгенерировано ", count, " 3D-кустов травы!")
