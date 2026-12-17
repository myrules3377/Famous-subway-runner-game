extends SceneTree
## Phase 3 deterministic gameplay-director tests.

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures: Array[String] = []
	var state_machine: Node = root.get_node("GameStateMachine")
	var packed := load("res://scenes/boot.tscn") as PackedScene
	if packed == null:
		_finish(["Gameplay scene failed to load"])
		return
	var game := packed.instantiate()
	root.add_child(game)
	await physics_frame
	await physics_frame
	var director: Node = game.get_node_or_null("GameplayDirector")
	var runner: Node = game.get_node_or_null("Runner")
	if director == null or runner == null:
		failures.append("GameplayDirector or Runner missing")
	else:
		director.set("render_hazard_meshes", false)
		if not is_equal_approx(float(director.call("calculate_speed", 0.0)), 12.0):
			failures.append("Base run speed is incorrect")
		if not is_equal_approx(float(director.call("calculate_speed", 100.0)), 12.75):
			failures.append("Speed did not increase at 100m")
		if not is_equal_approx(float(director.call("calculate_speed", 5000.0)), 22.0):
			failures.append("Speed did not clamp at maximum")
		if int(director.call("calculate_difficulty", 0.0)) != 1:
			failures.append("Starting difficulty should be level 1")
		if int(director.call("calculate_difficulty", 300.0)) != 3:
			failures.append("Difficulty progression at 300m is incorrect")
		if float(director.call("get_wave_gap")) < 22.0:
			failures.append("Wave gap dropped below fairness minimum")
		director.call("set_random_seed", 20261218)
		var seeded_pattern: Array = director.call("generate_pattern")
		director.call("set_random_seed", 20261218)
		var repeated_pattern: Array = director.call("generate_pattern")
		if seeded_pattern != repeated_pattern:
			failures.append("Fixed random seed did not reproduce the same obstacle pattern")
		director.call("set_random_seed", 20261218)
		for _iteration in 200:
			var pattern: Array = director.call("generate_pattern")
			if pattern.is_empty() or pattern.size() > 2:
				failures.append("Pattern must block one or two lanes only")
				break
			var lanes: Dictionary = {}
			for item in pattern:
				var lane := int(item["lane"])
				if lane < 0 or lane > 2 or lanes.has(lane):
					failures.append("Pattern contains invalid or duplicate lane")
				lanes[lane] = true
				if not ["barrier", "gate"].has(String(item["kind"])):
					failures.append("Pattern generated unsupported hazard type")
			if lanes.size() >= 3:
				failures.append("Pattern has no safe lane")
				break
		game.call("start_run")
		if not bool(state_machine.call("is_running")):
			failures.append("Starting a run did not enter RUNNING")
		if int(director.get("score")) != 0 or float(director.get("distance_meters")) != 0.0:
			failures.append("New run did not reset score and distance")
		if not is_equal_approx(float(runner.get("forward_speed")), 12.0):
			failures.append("Runner did not receive director base speed")
		director.set("_next_spawn_distance", 999999.0)
		director.call("_process", 13.0)
		if int(director.get("score")) != 156:
			failures.append("Distance-based score did not advance")
		if int(director.get("difficulty_level")) != 2:
			failures.append("Difficulty did not advance after 150m")
		if not is_equal_approx(float(runner.get("forward_speed")), 12.75):
			failures.append("Progressive speed was not applied to runner")
		game.call("toggle_pause")
		game.call("start_run")
		if not bool(state_machine.call("is_running")) or int(director.get("score")) != 156:
			failures.append("Resume button reset the run instead of preserving progress")
		var track: Node3D = game.get_node("Track")
		runner.position.z = -101.0
		director.call("_update_endless_track")
		if absf(runner.global_position.z - track.global_position.z) > 60.0:
			failures.append("Endless track reposition left runner outside track segment")
		director.call("start_run")
		director.set("_next_spawn_distance", 999999.0)
		director.call("_spawn_wave", -40.0)
		await process_frame
		var spawned := get_nodes_in_group("director_spawned_hazards")
		if spawned.is_empty() or spawned.size() > 2:
			failures.append("Director did not spawn a valid obstacle wave")
		director.call("start_run")
		# start_run removes group membership synchronously; do not wait a frame,
		# because a live run intentionally schedules its next opening wave then.
		if not get_nodes_in_group("director_spawned_hazards").is_empty():
			failures.append("Restart did not clear previous generated hazards")
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("PASS: Phase 3 difficulty, fair patterns, spawning and reset tests.")
		quit(0)
	else:
		for failure in failures:
			push_error("FAIL: " + failure)
		quit(1)

func _finish(failures: Array[String]) -> void:
	for failure in failures:
		push_error("FAIL: " + failure)
	quit(1)
