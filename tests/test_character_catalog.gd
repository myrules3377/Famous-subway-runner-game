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
	var unique_names: Dictionary = {}
	for index in 50:
		var label: String = catalog.call("get_character_name", index)
		if label.is_empty():
			failures.append("Character %d has no display name." % index)
		elif unique_names.has(label):
			failures.append("Character names must be unique: %s" % label)
		else:
			unique_names[label] = true
	if unique_names.size() != 50:
		failures.append("All 50 characters must have distinct names.")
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
			if visual.get_child_count() < 35:
				failures.append("Character %d is missing VIP outfit, face, accessory and signature silhouette details." % index)
			if int(visual.get("_character_id")) != index:
				failures.append("Character %d did not preserve its unique visual identity." % index)
			visual.free()
	catalog.free()
	if failures.is_empty():
		print("PASS: 50 offline characters, bounds, selection and visual generation.")
		quit(0)
	else:
		for item in failures:
			push_error(item)
		quit(1)
