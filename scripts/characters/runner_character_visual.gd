extends Node3D
## Builds an original low-poly runner from Godot primitive meshes.
## All 50 identities are generated locally; no downloaded model or asset is required.

const PALETTE: Array[Color] = [
	Color("#19c2ff"), Color("#ff4d6d"), Color("#ffd166"), Color("#8ac926"),
	Color("#9b5de5"), Color("#f15bb5"), Color("#00bb9e"), Color("#ff7b00"),
	Color("#e0e1dd"), Color("#6c8cff")
]
const SKIN: Array[Color] = [
	Color("#f1c7a5"), Color("#d99a72"), Color("#9c6548"), Color("#70452f"), Color("#f4d2b1")
]
const HAIR: Array[Color] = [
	Color("#171717"), Color("#4b2e20"), Color("#d8a33e"), Color("#e8e8e8"), Color("#a52a2a")
]

var _left_arm: Node3D
var _right_arm: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _time := 0.0
var _character_id := 0

func setup(character_id: int) -> void:
	_character_id = posmod(character_id, 50)
	position.y = -0.9
	_build()

func _process(delta: float) -> void:
	_time += delta
	var swing := sin(_time * 10.0) * 0.42
	if _left_arm != null:
		_left_arm.rotation.x = swing
	if _right_arm != null:
		_right_arm.rotation.x = -swing
	if _left_leg != null:
		_left_leg.rotation.x = -swing
	if _right_leg != null:
		_right_leg.rotation.x = swing

func _build() -> void:
	for child in get_children():
		child.queue_free()
	var main_color: Color = PALETTE[_character_id % PALETTE.size()]
	var trim_color: Color = PALETTE[(_character_id * 3 + 4) % PALETTE.size()]
	var skin_color: Color = SKIN[(_character_id / 2) % SKIN.size()]
	var hair_color: Color = HAIR[(_character_id / 3) % HAIR.size()]
	var body_mat := _material(main_color)
	var trim_mat := _material(trim_color)
	var skin_mat := _material(skin_color)
	var hair_mat := _material(hair_color)
	var shoe_mat := _material(Color("#171b2b"))
	var torso := CapsuleMesh.new()
	torso.radius = 0.34
	torso.height = 0.9
	_part(self, torso, Vector3(0, 1.05, 0), Vector3(1, 1, 0.72), body_mat)
	var chest := BoxMesh.new()
	chest.size = Vector3(0.5, 0.12, 0.04)
	_part(self, chest, Vector3(0, 1.22, -0.245), Vector3.ONE, trim_mat)
	var head := SphereMesh.new()
	head.radius = 0.27
	head.height = 0.54
	_part(self, head, Vector3(0, 1.78, 0), Vector3(0.9, 1.0, 0.9), skin_mat)
	var hair := SphereMesh.new()
	hair.radius = 0.285
	hair.height = 0.28
	_part(self, hair, Vector3(0, 1.96, 0.015), Vector3(1, 0.62, 1), hair_mat)
	_left_arm = _limb(Vector3(-0.43, 1.25, 0), skin_mat, 0.48)
	_right_arm = _limb(Vector3(0.43, 1.25, 0), skin_mat, 0.48)
	_left_leg = _limb(Vector3(-0.18, 0.48, 0), body_mat, 0.58)
	_right_leg = _limb(Vector3(0.18, 0.48, 0), body_mat, 0.58)
	var left_shoe := BoxMesh.new()
	left_shoe.size = Vector3(0.24, 0.16, 0.38)
	_part(self, left_shoe, Vector3(-0.18, 0.12, -0.08), Vector3.ONE, shoe_mat)
	var right_shoe := BoxMesh.new()
	right_shoe.size = Vector3(0.24, 0.16, 0.38)
	_part(self, right_shoe, Vector3(0.18, 0.12, -0.08), Vector3.ONE, shoe_mat)
	var bag := BoxMesh.new()
	bag.size = Vector3(0.42, 0.5, 0.2)
	_part(self, bag, Vector3(0, 1.08, 0.29), Vector3.ONE, trim_mat)
	_add_identity_detail(trim_mat, hair_mat)

func _add_identity_detail(accent: Material, hair_material: Material) -> void:
	match _character_id % 5:
		0:
			var cap := BoxMesh.new()
			cap.size = Vector3(0.58, 0.09, 0.42)
			_part(self, cap, Vector3(0, 2.02, -0.03), Vector3.ONE, accent)
		1:
			var band := BoxMesh.new()
			band.size = Vector3(0.56, 0.08, 0.08)
			_part(self, band, Vector3(0, 1.84, -0.245), Vector3.ONE, accent)
		2:
			var badge := SphereMesh.new()
			badge.radius = 0.11
			badge.height = 0.12
			_part(self, badge, Vector3(0.19, 1.36, -0.27), Vector3.ONE, hair_material)
		3:
			var shoulder := BoxMesh.new()
			shoulder.size = Vector3(0.18, 0.2, 0.18)
			_part(self, shoulder, Vector3(-0.42, 1.52, 0), Vector3.ONE, accent)
		_:
			var belt := BoxMesh.new()
			belt.size = Vector3(0.55, 0.1, 0.42)
			_part(self, belt, Vector3(0, 0.77, 0), Vector3.ONE, accent)

func _limb(position_value: Vector3, material: Material, length: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = position_value
	add_child(pivot)
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.12
	mesh.height = length
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position.y = -length * 0.38
	pivot.add_child(part)
	return pivot

func _part(parent: Node3D, mesh_resource: Mesh, position_value: Vector3, scale_value: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh_resource
	instance.position = position_value
	instance.scale = scale_value
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _material(color_value: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color_value
	material.roughness = 0.72
	return material
