extends Node3D
## Distance-driven gameplay director: fair obstacle waves, speed ramp and endless track.

signal stats_updated(distance_meters: float, score: int, run_speed: float, difficulty: int)
signal wave_spawned(obstacle_count: int, safe_lane: int)

@export var base_speed: float = 12.0
@export var maximum_speed: float = 22.0
@export var speed_step: float = 0.75
@export var speed_step_distance: float = 100.0
@export var difficulty_step_distance: float = 150.0
@export var spawn_ahead_distance: float = 55.0
@export var base_wave_gap: float = 34.0
@export var minimum_wave_gap: float = 22.0
@export var track_length: float = 120.0
@export var render_hazard_meshes: bool = true

@onready var runner: CharacterBody3D = get_node("../Runner")
@onready var track: StaticBody3D = get_node("../Track")

var distance_meters: float = 0.0
var score: int = 0
var difficulty_level: int = 1
var current_speed: float = 12.0
var _next_spawn_distance: float = 0.0
var _rng := RandomNumberGenerator.new()
var _spawned_hazards: Array[StaticBody3D] = []

func _ready() -> void:
	_rng.randomize()
	current_speed = base_speed
	runner.forward_speed = current_speed

func _process(delta: float) -> void:
	if not GameStateMachine.is_running():
		return
	distance_meters += current_speed * delta
	score = int(floor(distance_meters))
	_update_difficulty()
	_update_endless_track()
	_cleanup_passed_hazards()
	if distance_meters >= _next_spawn_distance:
		_spawn_wave(runner.global_position.z - spawn_ahead_distance)
		_next_spawn_distance = distance_meters + get_wave_gap()
	EventBus.score_changed.emit(score)
	stats_updated.emit(distance_meters, score, current_speed, difficulty_level)

func start_run() -> void:
	distance_meters = 0.0
	score = 0
	difficulty_level = 1
	current_speed = base_speed
	_next_spawn_distance = 0.0
	runner.forward_speed = current_speed
	_clear_spawned_hazards()
	EventBus.score_changed.emit(0)
	stats_updated.emit(0.0, 0, current_speed, difficulty_level)

func set_random_seed(seed_value: int) -> void:
	_rng.seed = seed_value

func calculate_speed(distance_value: float) -> float:
	var steps := int(floor(maxf(distance_value, 0.0) / speed_step_distance))
	return minf(base_speed + float(steps) * speed_step, maximum_speed)

func calculate_difficulty(distance_value: float) -> int:
	return 1 + int(floor(maxf(distance_value, 0.0) / difficulty_step_distance))

func get_wave_gap() -> float:
	return maxf(minimum_wave_gap, base_wave_gap - float(difficulty_level - 1) * 1.2)

func _update_difficulty() -> void:
	difficulty_level = calculate_difficulty(distance_meters)
	current_speed = calculate_speed(distance_meters)
	runner.forward_speed = current_speed

func generate_pattern() -> Array[Dictionary]:
	var pattern: Array[Dictionary] = []
	var double_chance := minf(0.25 + float(difficulty_level - 1) * 0.07, 0.8)
	var obstacle_count := 2 if _rng.randf() < double_chance else 1
	var lanes: Array[int] = [0, 1, 2]
	# Fisher-Yates shuffle driven by this director's RNG for reproducible runs/tests.
	for index in range(lanes.size() - 1, 0, -1):
		var swap_index := _rng.randi_range(0, index)
		var temporary_lane: int = lanes[index]
		lanes[index] = lanes[swap_index]
		lanes[swap_index] = temporary_lane
	for index in obstacle_count:
		var kind := "barrier" if _rng.randf() < 0.55 else "gate"
		pattern.append({"lane": lanes[index], "kind": kind})
	return pattern

func _spawn_wave(world_z: float) -> void:
	var pattern := generate_pattern()
	var occupied: Dictionary = {}
	for obstacle_data in pattern:
		var lane_index: int = int(obstacle_data["lane"])
		occupied[lane_index] = true
		_spawn_obstacle(lane_index, String(obstacle_data["kind"]), world_z)
	var safe_lane := 0
	for lane in 3:
		if not occupied.has(lane):
			safe_lane = lane
			break
	wave_spawned.emit(pattern.size(), safe_lane)

func _spawn_obstacle(lane_index: int, kind: String, world_z: float) -> void:
	var obstacle := StaticBody3D.new()
	obstacle.name = "Spawned_%s_L%d" % [kind.capitalize(), lane_index]
	obstacle.add_to_group("hazards")
	obstacle.add_to_group("director_spawned_hazards")
	obstacle.position = Vector3(float(lane_index - 1) * 2.4, 0.0, world_z)
	var obstacle_size := Vector3(1.7, 0.8, 0.8)
	if kind == "gate":
		obstacle_size = Vector3(1.7, 0.35, 0.8)
		obstacle.position.y = 1.65
	else:
		obstacle.position.y = 0.4
	var box_shape := BoxShape3D.new()
	box_shape.size = obstacle_size
	var collision := CollisionShape3D.new()
	collision.shape = box_shape
	if render_hazard_meshes:
		var box_mesh := BoxMesh.new()
		box_mesh.size = obstacle_size
		var mesh_instance := MeshInstance3D.new()
		mesh_instance.mesh = box_mesh
		var hazard_material := StandardMaterial3D.new()
		hazard_material.albedo_color = Color("#ff7043") if kind == "barrier" else Color("#00bcd4")
		hazard_material.metallic = 0.42
		hazard_material.roughness = 0.3
		hazard_material.emission_enabled = true
		hazard_material.emission = Color("#ff3d00") if kind == "barrier" else Color("#00e5ff")
		hazard_material.emission_energy_multiplier = 0.45
		mesh_instance.material_override = hazard_material
		obstacle.add_child(mesh_instance)
	obstacle.add_child(collision)
	add_child(obstacle)
	_spawned_hazards.append(obstacle)

func _cleanup_passed_hazards() -> void:
	for hazard in _spawned_hazards.duplicate():
		if not is_instance_valid(hazard):
			_spawned_hazards.erase(hazard)
		elif runner.global_position.z < hazard.global_position.z - 5.0:
			hazard.remove_from_group("director_spawned_hazards")
			hazard.remove_from_group("hazards")
			_spawned_hazards.erase(hazard)
			hazard.queue_free()

func _clear_spawned_hazards() -> void:
	for hazard in _spawned_hazards:
		if is_instance_valid(hazard):
			hazard.remove_from_group("director_spawned_hazards")
			hazard.remove_from_group("hazards")
			hazard.queue_free()
	_spawned_hazards.clear()

func _update_endless_track() -> void:
	if runner.global_position.z < track.global_position.z - track_length * 0.375:
		track.global_position.z = runner.global_position.z - track_length * 0.46
