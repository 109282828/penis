extends Node3D

var target_position = Vector3.ZERO
var marker_mesh: MeshInstance3D

func _ready():
	# Создаем светящийся цилиндр
	marker_mesh = MeshInstance3D.new()
	var mesh = CylinderMesh.new()
	mesh.top_radius = 2.0
	mesh.bottom_radius = 2.0
	mesh.height = 100.0
	marker_mesh.mesh = mesh
	
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0, 1, 0, 0.5) # Зеленый полупрозрачный
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	marker_mesh.material_override = mat
	
	add_child(marker_mesh)
	visible = false

func set_target(pos: Vector3):
	target_position = pos
	global_position = pos + Vector3(0, 50, 0) # Ставим столб в небо
	visible = true

func clear_target():
	visible = false
