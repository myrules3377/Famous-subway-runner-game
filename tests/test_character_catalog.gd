extends SceneTree
## Offline character catalog and procedural visual regression tests.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var failures: Array[String] = []
	var catalog: Node = (load("res://scripts/services/character_catalog.gd") as Script).new()
	root.add_child(catalog)
	await process_frame
	if catalog.call("get_character_count") != 50:
		failures.append("Catalog must expose exactly 50 characters.")
	for index in 50:
		var label: String = catalog.call("get_character_name", index)
		if label.is_empty():
			failures.append("Character %d has no display name." % index)
	if bool(catalog.call("select_character", 49)) and int(catalog.get("selected_id")) != 49:
		failures.append("Last character could not be selected.")
	if bool(catalog.call("select_character", 50)):
		failures.append("Out-of-range character selection was accepted.")
	var visual_script = load("res://scripts/characters/runner_character_visual.gd")
	if visual_script == null:
		failures.append("Procedural character visual script is missing.")
	else:
		for index in 50:
			var visual: Node3D = Node3D.new()
			visual.set_script(visual_script)
			root.add_child(visual)
			visual.call("setup", index)
			if not is_equal_approx(visual.position.y, -0.9):
				failures.append("Character %d is not grounded at runner origin." % index)
			if visual.get_child_count() < 8:
				failures.append("Character %d did not build its expected visual parts." % index)
			visual.free()
	catalog.free()
	if failures.is_empty():
		print("PASS: 50 offline characters, bounds, selection and visual generation.")
		quit(0)
	else:
		for item in failures:
			push_error(item)
		quit(1)
