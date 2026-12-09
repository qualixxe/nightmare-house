extends Node3D

const SurfaceDetail = preload("res://scripts/surface_detail.gd")
const Interactable = preload("res://scripts/interactable.gd")

func _ready() -> void:
	_build_corridor()
	_build_table_and_key()
	_build_locked_door()

func _create_box(parent: Node, pos: Vector3, size: Vector3, color: Color, rough: float) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	parent.add_child(body)

	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh_inst.mesh = box
	SurfaceDetail.apply_grunge_material(mesh_inst, color, Vector3(0.5, 0.5, 0.5), rough)
	body.add_child(mesh_inst)

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)

	return body

func _build_corridor() -> void:
	# Пол и потолок
	_create_box(self, Vector3(0, -0.1, 0), Vector3(5, 0.2, 18), Color(0.16, 0.12, 0.09), 0.8)
	_create_box(self, Vector3(0, 3.3, 0), Vector3(5, 0.2, 18), Color(0.12, 0.12, 0.11), 0.95)
	# Боковые стены и торцы
	_create_box(self, Vector3(-2.5, 1.6, 0), Vector3(0.3, 3.2, 18), Color(0.22, 0.20, 0.17), 0.9)
	_create_box(self, Vector3(2.5, 1.6, 0), Vector3(0.3, 3.2, 18), Color(0.22, 0.20, 0.17), 0.9)
	_create_box(self, Vector3(0, 1.6, 9), Vector3(5, 3.2, 0.3), Color(0.20, 0.18, 0.16), 0.9)
	_create_box(self, Vector3(0, 1.6, -9), Vector3(5, 3.2, 0.3), Color(0.20, 0.18, 0.16), 0.9)

	# Перегородка с проемом под дверь на Z = 0
	_create_box(self, Vector3(-1.55, 1.6, 0), Vector3(1.9, 3.2, 0.25), Color(0.20, 0.18, 0.16), 0.9)
	_create_box(self, Vector3(1.55, 1.6, 0), Vector3(1.9, 3.2, 0.25), Color(0.20, 0.18, 0.16), 0.9)
	_create_box(self, Vector3(0, 2.7, 0), Vector3(1.2, 1.0, 0.25), Color(0.20, 0.18, 0.16), 0.9)

func _build_table_and_key() -> void:
	# Старый деревянный стол у стены
	_create_box(self, Vector3(-1.6, 0.75, 4.5), Vector3(1.1, 0.08, 1.8), Color(0.24, 0.15, 0.08), 0.75)
	_create_box(self, Vector3(-2.05, 0.37, 3.7), Vector3(0.1, 0.75, 0.1), Color(0.20, 0.12, 0.06), 0.8)
	_create_box(self, Vector3(-1.15, 0.37, 3.7), Vector3(0.1, 0.75, 0.1), Color(0.20, 0.12, 0.06), 0.8)
	_create_box(self, Vector3(-2.05, 0.37, 5.3), Vector3(0.1, 0.75, 0.1), Color(0.20, 0.12, 0.06), 0.8)
	_create_box(self, Vector3(-1.15, 0.37, 5.3), Vector3(0.1, 0.75, 0.1), Color(0.20, 0.12, 0.06), 0.8)

	# Ключ на столе
	var key_root := Node3D.new()
	key_root.position = Vector3(-1.5, 0.82, 4.5)
	key_root.set_script(Interactable)
	key_root.object_type = "Key"
	key_root.item_id = "rusty_key"
	key_root.prompt_text = "Взять ржавый ключ"
	add_child(key_root)

	var key_body := StaticBody3D.new()
	key_root.add_child(key_body)

	var key_mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.22, 0.04, 0.09)
	key_mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.65, 0.45, 0.25)
	mat.metallic = 0.85
	mat.roughness = 0.35
	key_mesh.material_override = mat
	key_body.add_child(key_mesh)

	var key_col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.3, 0.2, 0.3)
	key_col.shape = shape
	key_body.add_child(key_col)

func _build_locked_door() -> void:
	# Петля двери в левом краю проема
	var door_hinge := Node3D.new()
	door_hinge.position = Vector3(-0.6, 0, 0)
	door_hinge.set_script(Interactable)
	door_hinge.object_type = "Door"
	door_hinge.item_id = "rusty_key"
	door_hinge.is_locked = true
	door_hinge.prompt_text = "Открыть дверь"
	add_child(door_hinge)

	_create_box(door_hinge, Vector3(0.6, 1.1, 0), Vector3(1.2, 2.2, 0.1), Color(0.28, 0.17, 0.09), 0.7)
