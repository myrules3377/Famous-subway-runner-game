extends Node3D
## Original, mobile-scalable procedural Subway Nexus environment.
## Reuses three GPU-instanced world segments; all geometry/materials are generated locally.

@export var runner_path: NodePath = NodePath("../Runner")
@export_range(30.0, 120.0, 5.0) var segment_length: float = 60.0
@export_range(2, 5, 1) var segment_count: int = 3
@export var auto_weather: bool = true

const WEATHER_MODES: Array[StringName] = [&"rain", &"snow", &"dust"]
const QUALITY_PARTICLE_COUNTS: Array[int] = [70, 180, 360]
const NEXUS_CYAN := Color("#00e5ff")
const NEXUS_GOLD := Color("#ffd166")

var _runner: Node3D
var _segments: Array[Node3D] = []
var _lights: Array[OmniLight3D] = []
var _weather: GPUParticles3D
var _world_environment: WorldEnvironment
var _weather_mode: StringName = &"rain"
var _graphics_quality: int = 1
var _weather_cycle: int = -1
var _segment_recycle_count: int = 0
var _total_instanced_meshes: int = 0

func _ready() -> void:
	_runner = get_node_or_null(runner_path) as Node3D
	_create_environment()
	for index in segment_count:
		var segment := Node3D.new()
		segment.name = "WorldSegment_%02d" % index
		add_child(segment)
		segment.position.z = -float(index) * segment_length
		_segments.append(segment)
		_build_segment(segment, index)
	_create_weather()
	apply_graphics_quality(int(SettingsService.get_setting("graphics", "quality", 1)))

func _process(_delta: float) -> void:
	if _runner == null:
		return
	for segment in _segments:
		if segment.global_position.z > _runner.global_position.z + segment_length:
			var farthest_z := segment.global_position.z
			for other in _segments:
				farthest_z = minf(farthest_z, other.global_position.z)
			segment.global_position.z = farthest_z - segment_length
			_segment_recycle_count += 1
			_rebuild_recycled_segment(segment)
	if _weather != null:
		_weather.global_position = _runner.global_position + Vector3(0.0, 5.5, -16.0)
	if auto_weather:
		var distance_meters := maxf(-_runner.global_position.z, 0.0)
		var cycle := int(floor(distance_meters / 450.0))
		if cycle != _weather_cycle:
			_weather_cycle = cycle
			set_weather_mode(WEATHER_MODES[posmod(cycle, WEATHER_MODES.size())])

func _create_environment() -> void:
	_world_environment = WorldEnvironment.new()
	_world_environment.name = "NexusAtmosphere"
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#071321")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#8ba9c5")
	environment.ambient_light_energy = 0.48
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.05
	environment.glow_enabled = true
	environment.glow_intensity = 0.35
	environment.glow_bloom = 0.08
	environment.fog_enabled = true
	environment.fog_light_color = Color("#162a3c")
	environment.fog_density = 0.006
	environment.fog_sun_scatter = 0.12
	_world_environment.environment = environment
	add_child(_world_environment)

func _build_segment(segment: Node3D, theme_index: int) -> void:
	for child in segment.get_children():
		child.queue_free()
	var concrete := _material(Color("#202a36"), 0.12, 0.82)
	var wet_concrete := _material(Color("#182733"), 0.38, 0.24)
	var steel := _material(Color("#778b9b"), 0.82, 0.28)
	var dark_steel := _material(Color("#293746"), 0.72, 0.38)
	var wall_material := _material(Color("#182b3b"), 0.22, 0.72)
	var glass := _material(Color("#6bbbd0"), 0.32, 0.12, Color("#1c7288"), 0.45)
	var cyan_glow := _material(NEXUS_CYAN, 0.18, 0.2, NEXUS_CYAN, 2.2)
	var gold_glow := _material(NEXUS_GOLD, 0.2, 0.25, NEXUS_GOLD, 1.6)
	var floor := BoxMesh.new()
	floor.size = Vector3(14.0, 0.24, segment_length)
	_add_mesh(segment, floor, Vector3(0.0, -0.32, 0.0), wet_concrete)
	var rail_mesh := BoxMesh.new()
	rail_mesh.size = Vector3(0.16, 0.2, segment_length)
	var rail_transforms: Array[Transform3D] = []
	for x in [-1.62, 1.62]:
		rail_transforms.append(Transform3D(Basis.IDENTITY, Vector3(x, -0.12, 0.0)))
	_add_multimesh(segment, rail_mesh, rail_transforms, steel)
	var sleeper_mesh := BoxMesh.new()
	sleeper_mesh.size = Vector3(6.0, 0.12, 0.34)
	var sleepers: Array[Transform3D] = []
	for index in range(30):
		sleepers.append(Transform3D(Basis.IDENTITY, Vector3(0.0, -0.18, -segment_length * 0.48 + float(index) * 2.0)))
	_add_multimesh(segment, sleeper_mesh, sleepers, dark_steel)
	var lane_glow := BoxMesh.new()
	lane_glow.size = Vector3(0.035, 0.025, segment_length)
	var lane_transforms: Array[Transform3D] = []
	for x in [-1.2, 1.2]:
		lane_transforms.append(Transform3D(Basis.IDENTITY, Vector3(x, -0.055, 0.0)))
	_add_multimesh(segment, lane_glow, lane_transforms, cyan_glow)
	var wall_mesh := BoxMesh.new()
	wall_mesh.size = Vector3(0.32, 5.2, segment_length)
	_add_mesh(segment, wall_mesh, Vector3(-7.0, 2.2, 0.0), wall_material)
	_add_mesh(segment, wall_mesh, Vector3(7.0, 2.2, 0.0), wall_material)
	var wall_trim := BoxMesh.new()
	wall_trim.size = Vector3(0.08, 0.1, segment_length)
	_add_mesh(segment, wall_trim, Vector3(-6.78, 4.35, 0.0), cyan_glow)
	_add_mesh(segment, wall_trim, Vector3(6.78, 4.35, 0.0), cyan_glow)
	var pillar_mesh := BoxMesh.new()
	pillar_mesh.size = Vector3(0.62, 4.7, 0.62)
	var pillars: Array[Transform3D] = []
	for index in range(6):
		var z := -segment_length * 0.42 + float(index) * 10.0
		pillars.append(Transform3D(Basis.IDENTITY, Vector3(-6.45, 2.05, z)))
		pillars.append(Transform3D(Basis.IDENTITY, Vector3(6.45, 2.05, z)))
	_add_multimesh(segment, pillar_mesh, pillars, concrete)
	var beam_mesh := BoxMesh.new()
	beam_mesh.size = Vector3(14.0, 0.2, 0.28)
	var beams: Array[Transform3D] = []
	for index in range(8):
		beams.append(Transform3D(Basis.IDENTITY, Vector3(0.0, 4.85, -segment_length * 0.46 + float(index) * 8.5)))
	_add_multimesh(segment, beam_mesh, beams, dark_steel)
	var light_mesh := BoxMesh.new()
	light_mesh.size = Vector3(1.45, 0.08, 0.42)
	var fixtures: Array[Transform3D] = []
	for index in range(5):
		fixtures.append(Transform3D(Basis.IDENTITY, Vector3(0.0, 4.62, -segment_length * 0.4 + float(index) * 15.0)))
	_add_multimesh(segment, light_mesh, fixtures, cyan_glow)
	_add_station_signs(segment, gold_glow, cyan_glow, theme_index)
	if theme_index % 3 == 1:
		_add_parked_train(segment, dark_steel, glass, gold_glow)
	elif theme_index % 3 == 2:
		_add_city_bridge(segment, concrete, glass, cyan_glow)
	for index in range(3):
		var light := OmniLight3D.new()
		light.name = "TunnelLight_%d" % index
		light.position = Vector3(0.0, 3.9, -20.0 + float(index) * 20.0)
		light.light_color = Color("#83dfff") if index % 2 == 0 else Color("#ffce80")
		light.light_energy = 0.65
		light.omni_range = 13.0
		light.shadow_enabled = false
		segment.add_child(light)
		_lights.append(light)

func _add_station_signs(parent: Node3D, gold: Material, cyan: Material, theme_index: int) -> void:
	for index in range(3):
		var z := -22.0 + float(index) * 22.0
		var sign_mesh := BoxMesh.new()
		sign_mesh.size = Vector3(2.7, 0.58, 0.12)
		_add_mesh(parent, sign_mesh, Vector3(0.0, 4.05, z), gold if index == 1 else cyan)
		var label := Label3D.new()
		label.text = ["NEXUS  •  LINE 01", "CENTRAL STATION", "KEEP MOVING"][posmod(index + theme_index, 3)]
		label.position = Vector3(0.0, 4.05, z - 0.08)
		label.font_size = 28
		label.outline_size = 5
		label.modulate = Color("#071321")
		label.no_depth_test = false
		parent.add_child(label)

func _add_parked_train(parent: Node3D, body_material: Material, window_material: Material, accent: Material) -> void:
	var side := -1.0 if posmod(_segment_recycle_count, 2) == 0 else 1.0
	var train_x := side * 5.15
	var body := BoxMesh.new()
	body.size = Vector3(2.2, 3.0, 18.0)
	_add_mesh(parent, body, Vector3(train_x, 1.55, -4.0), body_material)
	var windows := BoxMesh.new()
	windows.size = Vector3(0.055, 0.78, 1.65)
	var window_transforms: Array[Transform3D] = []
	for index in range(8):
		var inward_x := train_x - side * 1.12
		window_transforms.append(Transform3D(Basis.IDENTITY, Vector3(inward_x, 2.05, -11.0 + float(index) * 2.0)))
	_add_multimesh(parent, windows, window_transforms, window_material)
	var stripe := BoxMesh.new()
	stripe.size = Vector3(0.07, 0.13, 18.0)
	_add_mesh(parent, stripe, Vector3(train_x - side * 1.12, 1.35, -4.0), accent)

func _add_city_bridge(parent: Node3D, concrete: Material, glass: Material, cyan: Material) -> void:
	var railing := BoxMesh.new()
	railing.size = Vector3(0.18, 1.3, segment_length)
	_add_mesh(parent, railing, Vector3(-6.55, 0.55, 0.0), concrete)
	_add_mesh(parent, railing, Vector3(6.55, 0.55, 0.0), concrete)
	var buildings := BoxMesh.new()
	buildings.size = Vector3(1.0, 1.0, 1.0)
	var skyline: Array[Transform3D] = []
	for index in range(14):
		var side := -1.0 if index % 2 == 0 else 1.0
		var height := 5.0 + float((index * 7) % 9)
		var z := -segment_length * 0.45 + float(index) * 4.4
		var x := side * (9.0 + float(index % 3) * 1.8)
		var transform := Transform3D(Basis.IDENTITY.scaled(Vector3(2.8, height, 2.2)), Vector3(x, height * 0.5 - 0.2, z))
		skyline.append(transform)
	_add_multimesh(parent, buildings, skyline, glass)
	var skyline_lights := BoxMesh.new()
	skyline_lights.size = Vector3(0.08, 0.08, 1.3)
	var city_glow: Array[Transform3D] = []
	for index in range(14):
		var side := -1.0 if index % 2 == 0 else 1.0
		var height := 5.0 + float((index * 7) % 9)
		var z := -segment_length * 0.45 + float(index) * 4.4
		var x := side * (9.0 + float(index % 3) * 1.8) - side * 1.43
		city_glow.append(Transform3D(Basis.IDENTITY, Vector3(x, height * 0.6, z)))
	_add_multimesh(parent, skyline_lights, city_glow, cyan)

func _create_weather() -> void:
	_weather = GPUParticles3D.new()
	_weather.name = "LocalWeather"
	_weather.position = Vector3(0.0, 5.5, -16.0)
	_weather.amount = QUALITY_PARTICLE_COUNTS[_graphics_quality]
	_weather.lifetime = 1.4
	_weather.preprocess = 0.8
	_weather.explosiveness = 0.0
	_weather.emitting = true
	var process_material := ParticleProcessMaterial.new()
	process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process_material.emission_box_extents = Vector3(8.0, 5.0, 28.0)
	process_material.direction = Vector3(0.0, -1.0, 0.0)
	process_material.spread = 8.0
	process_material.gravity = Vector3(0.0, -9.8, 0.0)
	process_material.initial_velocity_min = 14.0
	process_material.initial_velocity_max = 20.0
	process_material.scale_min = 0.035
	process_material.scale_max = 0.07
	_weather.process_material = process_material
	var particle_mesh := QuadMesh.new()
	particle_mesh.size = Vector2(0.025, 0.42)
	var particle_material := StandardMaterial3D.new()
	particle_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	particle_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	particle_material.albedo_color = Color(0.65, 0.88, 1.0, 0.62)
	particle_mesh.material = particle_material
	_weather.draw_pass_1 = particle_mesh
	add_child(_weather)
	set_weather_mode(&"rain")

func set_weather_mode(mode: StringName) -> bool:
	if not WEATHER_MODES.has(mode) or _weather == null:
		return false
	_weather_mode = mode
	var process_material := _weather.process_material as ParticleProcessMaterial
	match mode:
		&"rain":
			_weather.lifetime = 1.4
			process_material.gravity = Vector3(0.0, -9.8, 0.0)
			process_material.initial_velocity_min = 14.0
			process_material.initial_velocity_max = 20.0
			process_material.scale_min = 0.035
			process_material.scale_max = 0.07
		&"snow":
			_weather.lifetime = 5.0
			process_material.gravity = Vector3(0.0, -1.4, 0.0)
			process_material.initial_velocity_min = 0.6
			process_material.initial_velocity_max = 1.8
			process_material.scale_min = 0.055
			process_material.scale_max = 0.12
		&"dust":
			_weather.lifetime = 4.0
			process_material.gravity = Vector3(0.0, 0.15, 0.0)
			process_material.initial_velocity_min = 0.2
			process_material.initial_velocity_max = 0.9
			process_material.scale_min = 0.025
			process_material.scale_max = 0.06
	_weather.restart()
	return true

func apply_graphics_quality(quality: int) -> void:
	_graphics_quality = clampi(quality, 0, 2)
	if _weather != null:
		_weather.amount = QUALITY_PARTICLE_COUNTS[_graphics_quality]
		_weather.visible = _graphics_quality > 0
	if _world_environment != null and _world_environment.environment != null:
		_world_environment.environment.fog_enabled = _graphics_quality > 0
		_world_environment.environment.glow_enabled = _graphics_quality > 1
	for light in _lights:
		if is_instance_valid(light):
			light.visible = _graphics_quality > 0
	var directional := get_parent().get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if directional != null:
		directional.shadow_enabled = _graphics_quality > 0

func get_segment_count() -> int:
	return _segments.size()

func get_weather_mode() -> StringName:
	return _weather_mode

func get_recycle_count() -> int:
	return _segment_recycle_count

func get_instanced_mesh_count() -> int:
	return _total_instanced_meshes

func get_graphics_quality() -> int:
	return _graphics_quality

func _rebuild_recycled_segment(segment: Node3D) -> void:
	_total_instanced_meshes = 0
	for child in segment.get_children():
		if child is OmniLight3D and is_instance_valid(child):
			_lights.erase(child)
	segment.get_children().map(func(child: Node) -> void: child.queue_free())
	_build_segment(segment, _segment_recycle_count)

func _add_multimesh(parent: Node3D, mesh: Mesh, transforms: Array[Transform3D], material: Material) -> MultiMeshInstance3D:
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = mesh
	multimesh.instance_count = transforms.size()
	for index in range(transforms.size()):
		multimesh.set_instance_transform(index, transforms[index])
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = multimesh
	instance.material_override = material
	instance.visibility_range_end = 150.0
	parent.add_child(instance)
	_total_instanced_meshes += 1
	return instance

func _add_mesh(parent: Node3D, mesh: Mesh, position_value: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = position_value
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _material(color_value: Color, metallic_value: float, roughness_value: float, emission_color: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color_value
	material.metallic = metallic_value
	material.roughness = roughness_value
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission_color
		material.emission_energy_multiplier = emission_energy
	return material
