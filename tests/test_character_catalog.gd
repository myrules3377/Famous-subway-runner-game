extends SceneTree
## 50 imported CC0 character assets, rigging, animation and selection regression tests.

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
	var unique_paths: Dictionary = {}
	for index in 50:
		var label: String = catalog.call("get_character_name", index)
		if label.is_empty() or unique_names.has(label):
			failures.append("Character %d has an empty or duplicate display name." % index)
		else:
			unique_names[label] = true
		var model_path: String = catalog.call("get_character_model_path", index)
		if model_path.is_empty() or unique_paths.has(model_path):
			failures.append("Character %d does not have a unique model asset path." % index)
			continue
		unique_paths[model_path] = true
		var model_scene := load(model_path) as PackedScene
		if model_scene == null:
			failures.append("Character %d GLB did not import as a PackedScene: %s" % [index, model_path])
			continue
		var model := model_scene.instantiate() as Node3D
		if model == null:
			failures.append("Character %d GLB root is not Node3D." % index)
			continue
		root.add_child(model)
		if _find_skeleton(model) == null:
			failures.append("Character %d is missing its humanoid Skeleton3D." % index)
		var player := _find_animation_player(model)
		if player == null or player.get_animation_list().size() < 10:
			failures.append("Character %d is missing its imported animation set." % index)
		model.queue_free()
		await process_frame
	if unique_names.size() != 50:
		failures.append("All 50 character names must be distinct.")
	if unique_paths.size() != 50:
		failures.append("All 50 model paths must be distinct.")
	if bool(catalog.call("select_character", 49)) and int(catalog.get("selected_id")) != 49:
		failures.append("Last character could not be selected.")
	if bool(catalog.call("select_character", 50)):
		failures.append("Out-of-range character selection was accepted.")
	if not bool(catalog.call("select_character", 0)):
		failures.append("Default character selection could not be restored.")
	catalog.free()
	if failures.is_empty():
		print("PASS: 50 unique imported rigged GLB characters, skeletons, animation sets and offline selection.")
		quit(0)
	else:
		for item in failures:
			push_error(item)
		quit(1)

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null
