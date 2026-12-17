extends SceneTree
## Phase 2 deterministic movement and state-flow checks.

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures: Array[String] = []
	var state_machine: Node = root.get_node("GameStateMachine")
	var packed := load("res://scenes/boot.tscn") as PackedScene
	if packed == null:
		failures.append("Playable boot scene failed to load")
		_finish(failures)
		return

	var game := packed.instantiate()
	root.add_child(game)
	await physics_frame
	await physics_frame
	var runner: Node = game.get_node_or_null("Runner")
	var director: Node = game.get_node("GameplayDirector")
	director.set("render_hazard_meshes", false)
	if runner == null:
		failures.append("Runner CharacterBody3D missing")
	else:
		if runner is not CharacterBody3D:
			failures.append("Runner is not CharacterBody3D")
		game.call("start_run")
		if not bool(state_machine.call("is_running")):
			failures.append("Start flow did not enter RUNNING")
		runner.call("request_lane_change", -1)
		if int(runner.get("lane_index")) != 0:
			failures.append("Left lane request did not select lane 0")
		runner.call("request_lane_change", 1)
		if int(runner.get("lane_index")) != 1:
			failures.append("Right lane request did not return to center")
		runner.call("_handle_swipe", Vector2(-120.0, 0.0))
		if int(runner.get("lane_index")) != 0:
			failures.append("Left swipe did not change lane")
		var touch_down := InputEventScreenTouch.new()
		touch_down.pressed = true
		touch_down.position = Vector2(220.0, 500.0)
		runner.call("_unhandled_input", touch_down)
		var touch_up := InputEventScreenTouch.new()
		touch_up.pressed = false
		touch_up.position = Vector2(320.0, 500.0)
		runner.call("_unhandled_input", touch_up)
		if int(runner.get("lane_index")) != 1:
			failures.append("Synthetic Android-style right swipe did not change lane")
		runner.call("request_lane_change", 1)
		runner.call("request_lane_change", 1)
		if int(runner.get("lane_index")) != 2:
			failures.append("Lane selection did not clamp to right lane")
		runner.call("request_lane_change", 1)
		if int(runner.get("lane_index")) != 2:
			failures.append("Lane selection exceeded right boundary")
		if not bool(runner.call("request_slide")):
			failures.append("Grounded runner could not slide")
		elif not bool(runner.get("is_sliding")):
			failures.append("Slide state did not activate")
		runner.call("_end_slide")
		if bool(runner.get("is_sliding")):
			failures.append("Slide state did not restore")
		if not bool(runner.call("request_jump")):
			failures.append("Grounded runner could not jump")
		else:
			var jump_velocity: Vector3 = runner.get("velocity")
			if jump_velocity.y <= 0.0:
				failures.append("Jump did not apply upward velocity")
		game.call("toggle_pause")
		if int(state_machine.get("current_state")) != 3:
			failures.append("Pause flow failed")
		game.call("toggle_pause")
		if not bool(state_machine.call("is_running")):
			failures.append("Resume flow failed")
		runner.emit_signal("obstacle_hit", &"test_barrier")
		if int(state_machine.get("current_state")) != 4:
			failures.append("Obstacle hit did not end the run")
		game.call("start_run")
		if not bool(state_machine.call("is_running")):
			failures.append("Restart flow did not begin a new run")
		if int(runner.get("lane_index")) != 1:
			failures.append("Restart did not reset runner to center lane")
		# Phase 3 moved obstacle creation into the Gameplay Director.
		game.get_node("GameplayDirector").call("_spawn_obstacle", 1, "barrier", -24.0)
		await process_frame
		# Exercise the actual barrier collision path, not only the signal callback.
		runner.position = Vector3(0.0, 0.9, -22.5)
		for _frame in 10:
			await physics_frame
		if int(state_machine.get("current_state")) != 4:
			failures.append("Physical barrier collision did not trigger GAME_OVER")
	game.queue_free()
	await process_frame

	if failures.is_empty():
		print("PASS: Phase 2 movement, parkour, pause, hit and restart tests.")
		quit(0)
	else:
		for failure in failures:
			push_error("FAIL: " + failure)
		quit(1)

func _finish(failures: Array[String]) -> void:
	for failure in failures:
		push_error("FAIL: " + failure)
	quit(1)
