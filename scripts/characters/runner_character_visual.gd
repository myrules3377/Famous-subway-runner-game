extends Node3D
## Builds an original stylized 3D runner with premium outfit and face accents.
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
	body_mat.metallic = 0.16
	body_mat.roughness = 0.34
	trim_mat.metallic = 0.62
	trim_mat.roughness = 0.23
	hair_mat.roughness = 0.3
	shoe_mat.roughness = 0.28
	var torso := CapsuleMesh.new()
	torso.radius = 0.34
	torso.height = 0.9
	_part(self, torso, Vector3(0, 1.05, 0), Vector3(1, 1, 0.72), body_mat)
	var chest := BoxMesh.new()
	chest.size = Vector3(0.5, 0.12, 0.04)
	_part(self, chest, Vector3(0, 1.22, 0.245), Vector3.ONE, trim_mat)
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
	_part(self, bag, Vector3(0, 1.08, -0.34), Vector3.ONE, trim_mat)
	_add_face_details(skin_mat, hair_mat, trim_mat)
	_add_outfit_details(body_mat, trim_mat, shoe_mat)
	_add_identity_detail(trim_mat, hair_mat)
	_add_premium_details(trim_mat, hair_mat, skin_mat, shoe_mat)
	_add_signature_style(body_mat, trim_mat, hair_mat, shoe_mat)


func _add_face_details(skin_material: Material, hair_material: Material, accent_material: Material) -> void:
	# Face details sit on the camera-facing (+Z) side of the head.
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.038
	eye_mesh.height = 0.07
	var eye_material := _material(Color("#172235"))
	_part(self, eye_mesh, Vector3(-0.095, 1.82, 0.236), Vector3(1.0, 1.0, 0.55), eye_material)
	_part(self, eye_mesh, Vector3(0.095, 1.82, 0.236), Vector3(1.0, 1.0, 0.55), eye_material)
	var brow := BoxMesh.new()
	brow.size = Vector3(0.095, 0.025, 0.025)
	_part(self, brow, Vector3(-0.095, 1.89, 0.24), Vector3.ONE, hair_material)
	_part(self, brow, Vector3(0.095, 1.89, 0.24), Vector3.ONE, hair_material)
	var nose := SphereMesh.new()
	nose.radius = 0.035
	nose.height = 0.07
	_part(self, nose, Vector3(0.0, 1.75, 0.255), Vector3(0.8, 1.0, 0.7), skin_material)
	var collar := BoxMesh.new()
	collar.size = Vector3(0.34, 0.11, 0.08)
	_part(self, collar, Vector3(0.0, 1.48, 0.19), Vector3.ONE, accent_material)

func _add_outfit_details(body_material: Material, accent_material: Material, shoe_material: Material) -> void:
	# Jacket shoulder panels and sleeve cuffs create a readable runner silhouette.
	var shoulder := SphereMesh.new()
	shoulder.radius = 0.19
	shoulder.height = 0.24
	_part(self, shoulder, Vector3(-0.34, 1.42, 0.0), Vector3(1.0, 0.85, 0.9), body_material)
	_part(self, shoulder, Vector3(0.34, 1.42, 0.0), Vector3(1.0, 0.85, 0.9), body_material)
	var cuff := CylinderMesh.new()
	cuff.top_radius = 0.125
	cuff.bottom_radius = 0.125
	cuff.height = 0.12
	_part(self, cuff, Vector3(-0.43, 0.92, 0.0), Vector3.ONE, accent_material)
	_part(self, cuff, Vector3(0.43, 0.92, 0.0), Vector3.ONE, accent_material)
	var belt := BoxMesh.new()
	belt.size = Vector3(0.48, 0.09, 0.38)
	_part(self, belt, Vector3(0.0, 0.78, 0.0), Vector3.ONE, accent_material)
	var sole := BoxMesh.new()
	sole.size = Vector3(0.27, 0.055, 0.41)
	_part(self, sole, Vector3(-0.18, 0.045, -0.075), Vector3.ONE, accent_material)
	_part(self, sole, Vector3(0.18, 0.045, -0.075), Vector3.ONE, accent_material)
	var shoe_top := BoxMesh.new()
	shoe_top.size = Vector3(0.2, 0.1, 0.22)
	_part(self, shoe_top, Vector3(-0.18, 0.16, 0.015), Vector3.ONE, shoe_material)
	_part(self, shoe_top, Vector3(0.18, 0.16, 0.015), Vector3.ONE, shoe_material)
	var zipper := BoxMesh.new()
	zipper.size = Vector3(0.025, 0.34, 0.025)
	_part(self, zipper, Vector3(0.0, 1.17, 0.265), Vector3.ONE, accent_material)

func _add_identity_detail(accent: Material, hair_material: Material) -> void:
	match _character_id % 5:
		0:
			var cap := SphereMesh.new()
			cap.radius = 0.31
			cap.height = 0.28
			_part(self, cap, Vector3(0, 2.01, 0.0), Vector3(1.0, 0.58, 1.0), accent)
			var brim := BoxMesh.new()
			brim.size = Vector3(0.42, 0.045, 0.22)
			_part(self, brim, Vector3(0, 1.98, 0.19), Vector3.ONE, accent)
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
	material.roughness = 0.48
	return material


func _add_premium_details(accent: Material, hair_material: Material, skin_material: Material, shoe_material: Material) -> void:
	# Metallic trims, layered streetwear and face accessories make each identity read clearly.
	var gold := _material(Color("#f5c451"))
	gold.metallic = 0.72
	gold.roughness = 0.24
	var dark := _material(Color("#101827"))
	var white := _material(Color("#f2f4f8"))
	var eye_black := _material(Color("#080d18"))
	var panel := BoxMesh.new()
	panel.size = Vector3(0.16, 0.43, 0.055)
	_part(self, panel, Vector3(-0.205, 1.12, 0.252), Vector3.ONE, accent)
	_part(self, panel, Vector3(0.205, 1.12, 0.252), Vector3.ONE, accent)
	var shoulder_badge := CylinderMesh.new()
	shoulder_badge.top_radius = 0.075
	shoulder_badge.bottom_radius = 0.075
	shoulder_badge.height = 0.035
	_part(self, shoulder_badge, Vector3(-0.34, 1.43, 0.205), Vector3.ONE, gold)
	_part(self, shoulder_badge, Vector3(0.34, 1.43, 0.205), Vector3.ONE, gold)
	var buckle := BoxMesh.new()
	buckle.size = Vector3(0.13, 0.12, 0.045)
	_part(self, buckle, Vector3(0, 0.78, 0.225), Vector3.ONE, gold)
	var shoe_stripe := BoxMesh.new()
	shoe_stripe.size = Vector3(0.19, 0.035, 0.035)
	_part(self, shoe_stripe, Vector3(-0.18, 0.17, 0.13), Vector3.ONE, white)
	_part(self, shoe_stripe, Vector3(0.18, 0.17, 0.13), Vector3.ONE, white)
	# Alternate eyewear, visors and face markings across the 50 original runners.
	match _character_id % 4:
		0:
			var lens := BoxMesh.new()
			lens.size = Vector3(0.19, 0.105, 0.035)
			_part(self, lens, Vector3(-0.095, 1.82, 0.258), Vector3.ONE, eye_black)
			_part(self, lens, Vector3(0.095, 1.82, 0.258), Vector3.ONE, eye_black)
			var bridge := BoxMesh.new()
			bridge.size = Vector3(0.055, 0.025, 0.04)
			_part(self, bridge, Vector3(0, 1.83, 0.265), Vector3.ONE, gold)
		1:
			var visor := BoxMesh.new()
			visor.size = Vector3(0.52, 0.12, 0.08)
			_part(self, visor, Vector3(0, 1.88, 0.22), Vector3.ONE, accent)
		2:
			var cheek_mark := SphereMesh.new()
			cheek_mark.radius = 0.035
			cheek_mark.height = 0.045
			_part(self, cheek_mark, Vector3(-0.19, 1.73, 0.225), Vector3.ONE, gold)
			_part(self, cheek_mark, Vector3(0.19, 1.73, 0.225), Vector3.ONE, gold)
		_:
			var mask := BoxMesh.new()
			mask.size = Vector3(0.34, 0.12, 0.045)
			_part(self, mask, Vector3(0, 1.68, 0.24), Vector3.ONE, dark)
	# Distinct head silhouettes: swept crest, twin tufts, hood rim, or headset.
	match _character_id % 5:
		0:
			var crest := CapsuleMesh.new()
			crest.radius = 0.09
			crest.height = 0.34
			_part(self, crest, Vector3(0, 2.08, 0.0), Vector3(1.0, 1.0, 0.8), hair_material)
		1:
			var tuft := SphereMesh.new()
			tuft.radius = 0.13
			tuft.height = 0.22
			_part(self, tuft, Vector3(-0.16, 2.04, 0.03), Vector3.ONE, hair_material)
			_part(self, tuft, Vector3(0.16, 2.04, 0.03), Vector3.ONE, hair_material)
		2:
			var hood_rim := TorusMesh.new()
			hood_rim.inner_radius = 0.25
			hood_rim.outer_radius = 0.31
			_part(self, hood_rim, Vector3(0, 1.84, -0.045), Vector3(1.0, 1.0, 0.7), accent)
		3:
			var headset := TorusMesh.new()
			headset.inner_radius = 0.255
			headset.outer_radius = 0.29
			_part(self, headset, Vector3(0, 1.8, 0), Vector3(1.0, 1.0, 0.9), gold)
		_:
			var hair_lock := BoxMesh.new()
			hair_lock.size = Vector3(0.14, 0.25, 0.12)
			_part(self, hair_lock, Vector3(0.12, 2.02, 0.19), Vector3.ONE, hair_material)
	# Wrist guards and glowing identity emblem.
	var wrist := CylinderMesh.new()
	wrist.top_radius = 0.14
	wrist.bottom_radius = 0.14
	wrist.height = 0.11
	_part(self, wrist, Vector3(-0.43, 0.91, 0), Vector3.ONE, gold)
	_part(self, wrist, Vector3(0.43, 0.91, 0), Vector3.ONE, gold)
	var emblem := SphereMesh.new()
	emblem.radius = 0.075
	emblem.height = 0.09
	var emblem_material := _material(Color("#00e5ff"))
	emblem_material.emission_enabled = true
	emblem_material.emission = Color("#00a9d6")
	_part(self, emblem, Vector3(0, 1.28, 0.29), Vector3(1.0, 0.8, 0.35), emblem_material)

func _add_signature_style(body_material: Material, accent_material: Material, hair_material: Material, shoe_material: Material) -> void:
	# Ten original silhouette families rotate across the 50 identities.
	var gold := _material(Color("#f7c85a"))
	gold.metallic = 0.82
	gold.roughness = 0.18
	var dark := _material(Color("#111827"))
	var white := _material(Color("#f4f7fb"))
	match _character_id % 10:
		0:
			var collar := TorusMesh.new()
			collar.inner_radius = 0.22
			collar.outer_radius = 0.29
			_part(self, collar, Vector3(0, 1.49, 0), Vector3(1.0, 0.75, 0.8), gold)
			var fin := BoxMesh.new()
			fin.size = Vector3(0.13, 0.34, 0.25)
			_part(self, fin, Vector3(-0.38, 1.53, -0.02), Vector3.ONE, accent_material)
			_part(self, fin, Vector3(0.38, 1.53, -0.02), Vector3.ONE, accent_material)
		1:
			var hood := SphereMesh.new()
			hood.radius = 0.34
			hood.height = 0.62
			_part(self, hood, Vector3(0, 1.79, -0.13), Vector3(1.0, 1.0, 0.7), dark)
		2:
			var strap := BoxMesh.new()
			strap.size = Vector3(0.09, 0.72, 0.07)
			strap.rotation_degrees.z = -18.0
			_part(self, strap, Vector3(-0.18, 1.18, 0.29), Vector3.ONE, gold)
		3:
			var vest := BoxMesh.new()
			vest.size = Vector3(0.54, 0.48, 0.1)
			_part(self, vest, Vector3(0, 1.12, 0.25), Vector3.ONE, dark)
			var plate := BoxMesh.new()
			plate.size = Vector3(0.28, 0.16, 0.035)
			_part(self, plate, Vector3(0, 1.22, 0.315), Vector3.ONE, accent_material)
		4:
			var crest := CapsuleMesh.new()
			crest.radius = 0.12
			crest.height = 0.48
			_part(self, crest, Vector3(0.08, 2.08, -0.03), Vector3(1.0, 1.0, 0.8), hair_material)
		5:
			var shoulder_mark := SphereMesh.new()
			shoulder_mark.radius = 0.105
			shoulder_mark.height = 0.12
			_part(self, shoulder_mark, Vector3(-0.34, 1.43, 0.23), Vector3.ONE, gold)
			_part(self, shoulder_mark, Vector3(0.34, 1.43, 0.23), Vector3.ONE, gold)
		6:
			var mask := BoxMesh.new()
			mask.size = Vector3(0.38, 0.16, 0.08)
			_part(self, mask, Vector3(0, 1.68, 0.27), Vector3.ONE, accent_material)
			var antenna := CylinderMesh.new()
			antenna.top_radius = 0.025
			antenna.bottom_radius = 0.045
			antenna.height = 0.32
			_part(self, antenna, Vector3(0.23, 2.12, 0), Vector3.ONE, gold)
		7:
			var sash := BoxMesh.new()
			sash.size = Vector3(0.16, 0.62, 0.08)
			sash.rotation_degrees.z = 20.0
			_part(self, sash, Vector3(0.19, 1.16, 0.29), Vector3.ONE, white)
			var pouch := BoxMesh.new()
			pouch.size = Vector3(0.2, 0.22, 0.16)
			_part(self, pouch, Vector3(0.27, 0.83, 0.22), Vector3.ONE, dark)
		8:
			var spike := PrismMesh.new()
			spike.size = Vector3(0.18, 0.25, 0.16)
			_part(self, spike, Vector3(-0.15, 2.08, 0.02), Vector3.ONE, hair_material)
			_part(self, spike, Vector3(0.15, 2.08, 0.02), Vector3.ONE, hair_material)
		9:
			var helmet := SphereMesh.new()
			helmet.radius = 0.32
			helmet.height = 0.48
			_part(self, helmet, Vector3(0, 1.91, -0.015), Vector3(1.0, 0.85, 0.9), dark)
			var brow := BoxMesh.new()
			brow.size = Vector3(0.5, 0.055, 0.1)
			_part(self, brow, Vector3(0, 1.9, 0.24), Vector3.ONE, gold)
	var emblem := BoxMesh.new()
	emblem.size = Vector3(0.12, 0.12, 0.035)
	emblem.rotation_degrees.z = float(_character_id % 4) * 15.0
	_part(self, emblem, Vector3(-0.22 if _character_id % 2 == 0 else 0.22, 1.35, 0.285), Vector3.ONE, gold)
	var chest_panel := BoxMesh.new()
	chest_panel.size = Vector3(0.34, 0.24, 0.035)
	_part(self, chest_panel, Vector3(0.0, 1.05, 0.30), Vector3.ONE, body_material)
	var boot_guard := BoxMesh.new()
	boot_guard.size = Vector3(0.22, 0.07, 0.08)
	_part(self, boot_guard, Vector3(-0.18, 0.18, 0.19), Vector3.ONE, shoe_material)
	_part(self, boot_guard, Vector3(0.18, 0.18, 0.19), Vector3.ONE, shoe_material)
