extends Node3D

func generate_grass(model: PackedScene, area_size: float, count: int):
	if not model:
		print("Модель травы не загружена!")
		return
		
	# Создаем MultiMesh для оптимизации (чтобы 3000 кустов не лагали)
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	
	# Достаем меш из твоей модели
	var instance = model.instantiate()
	var mesh_to_use = null
	
	# Ищем MeshInstance3D внутри модели (обычно он там один)
	for child in instance.get_children():
		if child is MeshInstance3D:
			mesh_to_use = child.mesh
			break
			
	instance.queue_free() # Удаляем временный экземпляр
	
	if not mesh_to_use:
		print("ОШИБКА: В модели grass.glb не найден 3D-меш!")
		return
		
	mm.mesh = mesh_to_use
	mm.instance_count = count
	
	# Расставляем траву
	for i in range(count):
		var transform = Transform3D()
		var x = randf_range(-area_size, area_size)
		var z = randf_range(-area_size, area_size)
		transform.origin = Vector3(x, 0, z)
		
		# Случайный поворот и размер
		transform = transform.rotated(Vector3.UP, randf_range(0, PI * 2))
		var s = randf_range(0.6, 1.3) # Разный размер кустов
		transform = transform.scaled(Vector3(s, s, s))
		
		mm.set_instance_transform(i, transform)
	
	var mmi = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	add_child(mmi)
	print("Сгенерировано ", count, " кустов 3D-травы!")
