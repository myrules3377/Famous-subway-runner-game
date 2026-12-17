extends SceneTree
## Lightweight smoke tests; exits non-zero when a foundation contract fails.

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures: Array[String] = []
	var state_machine := root.get_node_or_null("GameStateMachine")
	var event_bus := root.get_node_or_null("EventBus")
	var save_service := root.get_node_or_null("SaveService")
	var settings_service := root.get_node_or_null("SettingsService")

	if state_machine == null:
		failures.append("GameStateMachine autoload missing")
	if event_bus == null:
		failures.append("EventBus autoload missing")
	if save_service == null:
		failures.append("SaveService autoload missing")
	if settings_service == null:
		failures.append("SettingsService autoload missing")

	if state_machine != null:
		if not state_machine.transition_to(1):
			failures.append("BOOT -> MENU transition rejected")
		if not state_machine.transition_to(2):
			failures.append("MENU -> RUNNING transition rejected")
		if not state_machine.transition_to(3):
			failures.append("RUNNING -> PAUSED transition rejected")
		if not state_machine.transition_to(2):
			failures.append("PAUSED -> RUNNING transition rejected")
		if state_machine.current_state != 2:
			failures.append("State machine ended in unexpected state")

	var boot_scene := load("res://scenes/boot.tscn") as PackedScene
	if boot_scene == null:
		failures.append("Boot scene could not be loaded")
	else:
		var preview := boot_scene.instantiate()
		var track_mesh := preview.get_node_or_null("Track/TrackMesh") as MeshInstance3D
		var runner_mesh := preview.get_node_or_null("RunnerPlaceholder/RunnerMesh") as MeshInstance3D
		if track_mesh == null or track_mesh.mesh == null:
			failures.append("Track mesh resource is missing")
		if runner_mesh == null or runner_mesh.mesh == null:
			failures.append("Runner placeholder mesh resource is missing")
		preview.free()

	if save_service != null:
		var sample := {"best_score": 1234, "total_coins": 25, "runs_completed": 3}
		if not save_service.save_profile(sample):
			failures.append("Profile save returned false")
		else:
			var loaded: Dictionary = save_service.load_profile()
			if int(loaded.get("best_score", -1)) != 1234:
				failures.append("Saved profile did not round-trip")
			if not save_service.save_profile({"best_score": 2000}):
				failures.append("Second profile save failed")
			else:
				var corrupt := FileAccess.open(save_service.SAVE_PATH, FileAccess.WRITE)
				if corrupt != null:
					corrupt.store_string("{\"version\":999,\"profile\":{}}")
					corrupt.close()
					var recovered: Dictionary = save_service.load_profile()
					if int(recovered.get("best_score", -1)) != 1234:
						failures.append("Backup recovery did not restore previous profile")
				else:
					failures.append("Could not create corrupt-save recovery fixture")
		for path in [save_service.SAVE_PATH, save_service.TEMP_PATH, save_service.BACKUP_PATH]:
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

	if settings_service != null:
		if not settings_service.set_setting("audio", "master_volume", 0.5):
			failures.append("Settings save returned false")
		elif not is_equal_approx(float(settings_service.get_setting("audio", "master_volume")), 0.5):
			failures.append("Settings did not round-trip")
		if not settings_service.set_setting("audio", "master_volume", 2.0):
			failures.append("Settings clamp save returned false")
		elif not is_equal_approx(float(settings_service.get_setting("audio", "master_volume")), 1.0):
			failures.append("Audio volume was not clamped to 1.0")
		if FileAccess.file_exists(settings_service.SETTINGS_PATH):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_service.SETTINGS_PATH))

	if failures.is_empty():
		print("PASS: Subway Nexus foundation smoke tests.")
		quit(0)
	else:
		for failure in failures:
			push_error("FAIL: " + failure)
		quit(1)
